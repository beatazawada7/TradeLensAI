-- User scoping (Supabase auth / future RLS). Safe to run on existing DBs.
-- SQLAlchemy maps user_id to varchar(36) to stay driver-agnostic.

alter table trades
  add column if not exists user_id varchar(36);

-- Backfill: attach legacy rows to the default local dev user from .env (see README)
update trades
  set user_id = '00000000-0000-0000-0000-000000000001'
  where user_id is null
    or trim(user_id) = '';

create index if not exists idx_trades_user_id on trades(user_id);

alter table events
  add column if not exists user_id varchar(36);

create index if not exists idx_events_user_id on events(user_id);