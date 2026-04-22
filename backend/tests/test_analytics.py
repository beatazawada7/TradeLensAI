from __future__ import annotations

from datetime import datetime, timedelta

from app.models import Emotion, Trade
from app.services.analytics import summarize_trades


def test_summarize_trades_basic():
    now = datetime.utcnow()
    trades = [
        Trade(
            ticker="AAPL",
            entry_price=100,
            exit_price=103,
            quantity=10,
            entered_at=now,
            exited_at=now + timedelta(minutes=20),
            emotion=Emotion.calm,
            behavior_tags="",
        ),
        Trade(
            ticker="TSLA",
            entry_price=200,
            exit_price=190,
            quantity=2,
            entered_at=now,
            exited_at=now + timedelta(minutes=200),
            emotion=Emotion.anxious,
            behavior_tags="holding_loser",
        ),
    ]

    summary = summarize_trades(trades)

    assert summary["total_trades"] == 2
    assert summary["win_rate"] == 50.0
    assert "holding_loser" in summary["behavior_counts"]
