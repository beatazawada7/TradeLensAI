from sqlalchemy.orm import Session

from ..models import Event


def log_event(
    db: Session,
    event_type: str,
    aggregate_type: str,
    aggregate_id: int | None,
    payload: dict,
) -> None:
    event = Event(
        event_type=event_type,
        aggregate_type=aggregate_type,
        aggregate_id=aggregate_id,
        payload=payload,
    )
    db.add(event)
