-- Lightweight event store for event-driven workflow

create table if not exists events (
  id bigserial primary key,
  event_type varchar(100) not null,
  aggregate_type varchar(50) not null,
  aggregate_id bigint,
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_events_created_at on events(created_at desc);
create index if not exists idx_events_event_type on events(event_type);
create index if not exists idx_events_aggregate on events(aggregate_type, aggregate_id);
