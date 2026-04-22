from __future__ import annotations
from ..models import Trade


def pnl(trade: Trade) -> float:
    return round((trade.exit_price - trade.entry_price) * trade.quantity, 2)


def pnl_percent(trade: Trade) -> float:
    return round(((trade.exit_price - trade.entry_price) / trade.entry_price) * 100, 2)


def hold_minutes(trade: Trade) -> float:
    return round((trade.exited_at - trade.entered_at).total_seconds() / 60, 2)
