-- TradeLens AI baseline schema (Supabase/Postgres)

create type emotion as enum ('calm', 'neutral', 'anxious', 'fearful', 'overconfident');

create table if not exists trades (
  id bigserial primary key,
  ticker varchar(10) not null,
  entry_price double precision not null check (entry_price > 0),
  exit_price double precision not null check (exit_price > 0),
  quantity integer not null check (quantity > 0),
  entered_at timestamptz not null,
  exited_at timestamptz not null,
  notes text,
  setup_tag varchar(50),
  confidence integer check (confidence between 1 and 10),
  emotion emotion,
  behavior_tags text not null default '',
  created_at timestamptz not null default now(),
  constraint exited_after_entered check (exited_at > entered_at)
);

create index if not exists idx_trades_ticker on trades(ticker);
create index if not exists idx_trades_entered_at on trades(entered_at desc);
create index if not exists idx_trades_exited_at on trades(exited_at desc);
