from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from .. import models, schemas
from ..authn import UserContext
from ..db import get_db
from ..deps import get_user_context
from ..services import windows
from ..services.analytics import summarize_trades
from ..services.events import log_event

router = APIRouter(prefix="/analytics", tags=["analytics"])


@router.get("/summary", response_model=schemas.AnalyticsSummary)
def get_summary(
    user: UserContext = Depends(get_user_context),
    window: str = Query(default="session", pattern="^(daily|session)$"),
    db: Session = Depends(get_db),
):
    query = db.query(models.Trade).filter(models.Trade.user_id == user.user_id)
    query = windows.filter_trades_by_window(query, window)
    trades = query.all()
    summary = schemas.AnalyticsSummary(**summarize_trades(trades))

    log_event(
        db,
        event_type="analytics.summary_generated",
        aggregate_type="analytics",
        aggregate_id=None,
        payload={"total_trades": summary.total_trades, "window": window},
        user_id=user.user_id,
    )
    db.commit()

    return summary
