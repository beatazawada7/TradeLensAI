from __future__ import annotations
from ..models import Trade
from .metrics import hold_minutes, pnl_percent


def detect_behaviors(trade: Trade) -> list[str]:
    tags: list[str] = []
    trade_hold = hold_minutes(trade)
    pct = pnl_percent(trade)

    if trade.confidence is not None and trade.confidence <= 3:
        tags.append("low_confidence_trade")
    if pct < 0 and trade_hold > 180:
        tags.append("holding_loser")
    if pct > 1.0 and trade_hold < 15:
        tags.append("cut_winner_early")
    if trade.emotion and trade.emotion.value in {"anxious", "overconfident"}:
        tags.append("emotional_execution")

    return tags


def extract_behavior_tags(trade: Trade) -> list[str]:
    if not trade.behavior_tags:
        return []
    return [x for x in trade.behavior_tags.split(",") if x]
