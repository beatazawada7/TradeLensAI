from __future__ import annotations
from collections import Counter

from ..models import Trade
from .behaviors import extract_behavior_tags
from .metrics import hold_minutes, pnl


def summarize_trades(trades: list[Trade]) -> dict:
    if not trades:
        return {
            "total_trades": 0,
            "win_rate": 0.0,
            "total_pnl": 0.0,
            "avg_pnl": 0.0,
            "avg_hold_minutes": 0.0,
            "behavior_counts": {},
        }

    pnls = [pnl(t) for t in trades]
    holds = [hold_minutes(t) for t in trades]
    winners = len([x for x in pnls if x > 0])

    tags = Counter()
    for trade in trades:
        tags.update(extract_behavior_tags(trade))

    return {
        "total_trades": len(trades),
        "win_rate": round((winners / len(trades)) * 100, 2),
        "total_pnl": round(sum(pnls), 2),
        "avg_pnl": round(sum(pnls) / len(pnls), 2),
        "avg_hold_minutes": round(sum(holds) / len(holds), 2),
        "behavior_counts": dict(tags),
    }
