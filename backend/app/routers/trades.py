from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from .. import models, schemas
from ..db import get_db
from ..services.behaviors import detect_behaviors, extract_behavior_tags
from ..services.events import log_event
from ..services.metrics import hold_minutes, pnl, pnl_percent

router = APIRouter(prefix="/trades", tags=["trades"])


def _to_read_model(trade: models.Trade) -> schemas.TradeRead:
    return schemas.TradeRead(
        id=trade.id,
        ticker=trade.ticker,
        entry_price=trade.entry_price,
        exit_price=trade.exit_price,
        quantity=trade.quantity,
        entered_at=trade.entered_at,
        exited_at=trade.exited_at,
        notes=trade.notes,
        setup_tag=trade.setup_tag,
        confidence=trade.confidence,
        emotion=trade.emotion,
        behavior_tags=extract_behavior_tags(trade),
        pnl=pnl(trade),
        pnl_percent=pnl_percent(trade),
        hold_minutes=hold_minutes(trade),
    )


@router.post("", response_model=schemas.TradeRead)
def create_trade(payload: schemas.TradeCreate, db: Session = Depends(get_db)):
    if payload.exited_at <= payload.entered_at:
        raise HTTPException(status_code=400, detail="exited_at must be after entered_at")

    trade = models.Trade(**payload.model_dump())
    trade.behavior_tags = ",".join(detect_behaviors(trade))

    db.add(trade)
    db.flush()

    log_event(
        db,
        event_type="trade.created",
        aggregate_type="trade",
        aggregate_id=trade.id,
        payload={
            "ticker": trade.ticker,
            "pnl": pnl(trade),
            "behavior_tags": extract_behavior_tags(trade),
        },
    )

    db.commit()
    db.refresh(trade)
    return _to_read_model(trade)


@router.get("", response_model=list[schemas.TradeRead])
def list_trades(db: Session = Depends(get_db)):
    trades = db.query(models.Trade).order_by(models.Trade.entered_at.desc()).all()

    log_event(
        db,
        event_type="trade.listed",
        aggregate_type="trade",
        aggregate_id=None,
        payload={"count": len(trades)},
    )
    db.commit()

    return [_to_read_model(t) for t in trades]


@router.get("/{trade_id}", response_model=schemas.TradeRead)
def get_trade(trade_id: int, db: Session = Depends(get_db)):
    trade = db.query(models.Trade).filter(models.Trade.id == trade_id).first()
    if not trade:
        raise HTTPException(status_code=404, detail="Trade not found")

    log_event(
        db,
        event_type="trade.viewed",
        aggregate_type="trade",
        aggregate_id=trade.id,
        payload={"ticker": trade.ticker},
    )
    db.commit()

    return _to_read_model(trade)
