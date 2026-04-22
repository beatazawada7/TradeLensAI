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
- `GET /analytics/summary?window=session|daily` - windowed metrics + behavior counts
- `POST /coaching/summary` with `{ "window": "session|daily" }` - AI coaching insights (no financial advice)

## iOS App Screens
- Trades tab: list, add, detail view
- Analytics tab: summary metrics + behavior pattern counts by window (bar chart on iOS 16+)
- Coach tab: AI summary, strengths, weaknesses, and action items

## iOS API base URL (staging vs local)
- Default: `http://127.0.0.1:8000`
- Override in Xcode scheme: environment variable `TRADELENS_API_BASE` (e.g. `https://api.your-domain.com`)
- Or at runtime: `UserDefaults` key `tradelens.apiBaseURL`

## Authentication (Supabase-ready)
- All trade, analytics, and coaching routes are scoped by `user_id`.
- **Development (default):** `AUTH_ENFORCE=false` — clients without a token are assigned `DEFAULT_DEV_USER_ID`. The iOS app sends matching `X-User-Id`.
- **Production-style:** set `AUTH_ENFORCE=true` and configure `SUPABASE_JWT_SECRET`; clients send `Authorization: Bearer <Supabase session JWT>`. Optionally set `APIConfig.bearerToken` in the app.
- `GET /health` returns `auth_enforce` and `jwt_configured` for quick checks.

## Event-driven workflow
- `events` table records key system actions (`trade.created`, `trade.viewed`, `trade.listed`, `analytics.summary_generated`, `coaching.summary_generated`)
- API writes events on each endpoint call to support future async workflows and auditability

## Supabase/Postgres schema migrations
Run these SQL files in order inside Supabase SQL editor:

1. `backend/sql/001_init.sql`
2. `backend/sql/002_events.sql`
3. `backend/sql/003_user_ids.sql` (adds `user_id` to `trades` and `events`, backfills dev user)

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
