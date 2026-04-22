from __future__ import annotations
from datetime import datetime, timezone

from sqlalchemy.orm import Query

from ..models import Trade


def filter_trades_by_window(query: Query, window: str) -> Query:
    if window == "daily":
        now = datetime.now(timezone.utc)
        start_of_day = now.replace(hour=0, minute=0, second=0, microsecond=0)
        return query.filter(Trade.entered_at >= start_of_day)
    return query
