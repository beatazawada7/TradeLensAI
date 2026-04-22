from __future__ import annotations
from fastapi import FastAPI

from .db import Base, engine
from .routers import analytics, coaching, health, trades

Base.metadata.create_all(bind=engine)

app = FastAPI(title="TradeLens AI API", version="0.1.0")

app.include_router(health.router)
app.include_router(trades.router)
app.include_router(analytics.router)
app.include_router(coaching.router)
