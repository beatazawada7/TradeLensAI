from __future__ import annotations

from unittest.mock import MagicMock

from app.services import windows


def test_filter_session_is_noop():
    q = MagicMock()
    out = windows.filter_trades_by_window(q, "session")
    assert out is q
    q.filter.assert_not_called()
