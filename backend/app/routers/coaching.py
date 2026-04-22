from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from .. import models, schemas
from ..db import get_db
from ..services.coaching import generate_coaching
from ..services.events import log_event

router = APIRouter(prefix="/coaching", tags=["coaching"])


@router.post("/summary", response_model=schemas.CoachingResponse)
def coaching_summary(_: schemas.CoachingRequest, db: Session = Depends(get_db)):
    trades = db.query(models.Trade).all()
    result = schemas.CoachingResponse(**generate_coaching(trades))

    log_event(
        db,
        event_type="coaching.summary_generated",
        aggregate_type="coaching",
        aggregate_id=None,
        payload={
            "source": result.metadata.get("source", "unknown"),
            "trade_count": len(trades),
        },
    )
    db.commit()

    return result
