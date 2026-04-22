# TradeLens AI (MVP)

Production-quality MVP scaffold for retail day traders to analyze execution quality and behavioral patterns.

## Stack
- iOS app: SwiftUI (`ios/TradeLensAI`)
- API: FastAPI (`backend/app`)
- DB: Postgres / Supabase-compatible schema via SQLAlchemy models
- AI: OpenAI structured JSON outputs

## MVP Endpoints
- `POST /trades` - create trade log entry
- `GET /trades` - list trade history
- `GET /trades/{id}` - view trade details
- `GET /analytics/summary` - session metrics + behavior counts
- `POST /coaching/summary` - AI coaching insights (no financial advice)

## Event-driven workflow
- `events` table records key system actions (`trade.created`, `trade.viewed`, `trade.listed`, `analytics.summary_generated`, `coaching.summary_generated`)
- API writes events on each endpoint call to support future async workflows and auditability

## Supabase/Postgres schema migrations
Run these SQL files in order inside Supabase SQL editor:

1. `backend/sql/001_init.sql`
2. `backend/sql/002_events.sql`

## Run backend locally
```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
uvicorn app.main:app --reload
```

## Safety constraints implemented
- No brokerage integration in MVP
- No account credential storage
- AI prompt explicitly blocks stock recommendations and financial advice
- Input validation on all trade fields
