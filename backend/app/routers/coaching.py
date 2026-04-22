from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from .. import models, schemas
from ..authn import UserContext
from ..db import get_db
from ..deps import get_user_context
from ..services import windows
from ..services.coaching import generate_coaching
from ..services.events import log_event

router = APIRouter(prefix="/coaching", tags=["coaching"])


@router.post("/summary", response_model=schemas.CoachingResponse)
def coaching_summary(
    payload: schemas.CoachingRequest,
    user: UserContext = Depends(get_user_context),
    db: Session = Depends(get_db),
):
    query = db.query(models.Trade).filter(models.Trade.user_id == user.user_id)
    query = windows.filter_trades_by_window(query, payload.window)
    trades = query.all()
    result = schemas.CoachingResponse(**generate_coaching(trades))

    log_event(
        db,
        event_type="coaching.summary_generated",
        aggregate_type="coaching",
        aggregate_id=None,
        payload={
            "source": result.metadata.get("source", "unknown"),
            "trade_count": len(trades),
            "window": payload.window,
        },
        user_id=user.user_id,
    )
    db.commit()

    return result
