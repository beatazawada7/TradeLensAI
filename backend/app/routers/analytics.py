from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from .. import models, schemas
from ..db import get_db
from ..services.analytics import summarize_trades
from ..services.events import log_event

router = APIRouter(prefix="/analytics", tags=["analytics"])


@router.get("/summary", response_model=schemas.AnalyticsSummary)
def get_summary(db: Session = Depends(get_db)):
    trades = db.query(models.Trade).all()
    summary = schemas.AnalyticsSummary(**summarize_trades(trades))

    log_event(
        db,
        event_type="analytics.summary_generated",
        aggregate_type="analytics",
        aggregate_id=None,
        payload={"total_trades": summary.total_trades},
    )
    db.commit()

    return summary
