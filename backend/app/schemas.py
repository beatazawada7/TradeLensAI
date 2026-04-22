from __future__ import annotations
from datetime import datetime
from typing import Any

from pydantic import BaseModel, Field, field_validator

from .models import Emotion


class TradeBase(BaseModel):
    ticker: str = Field(min_length=1, max_length=10)
    entry_price: float = Field(gt=0)
    exit_price: float = Field(gt=0)
    quantity: int = Field(gt=0)
    entered_at: datetime
    exited_at: datetime
    notes: str | None = None
    setup_tag: str | None = Field(default=None, max_length=50)
    confidence: int | None = Field(default=None, ge=1, le=10)
    emotion: Emotion | None = None

    @field_validator("ticker")
    @classmethod
    def normalize_ticker(cls, value: str) -> str:
        return value.upper().strip()


class TradeCreate(TradeBase):
    pass


class TradeRead(TradeBase):
    id: int
    pnl: float
    pnl_percent: float
    hold_minutes: float
    behavior_tags: list[str]


class AnalyticsSummary(BaseModel):
    total_trades: int
    win_rate: float
    total_pnl: float
    avg_pnl: float
    avg_hold_minutes: float
    behavior_counts: dict[str, int]


class AnalyticsWindowRequest(BaseModel):
    window: str = Field(default="session", pattern="^(daily|session)$")


class CoachingRequest(BaseModel):
    window: str = Field(default="daily", pattern="^(daily|session)$")


class CoachingResponse(BaseModel):
    summary: str
    strengths: list[str]
    weaknesses: list[str]
    actions: list[str]
    metadata: dict[str, Any] = Field(default_factory=dict)
