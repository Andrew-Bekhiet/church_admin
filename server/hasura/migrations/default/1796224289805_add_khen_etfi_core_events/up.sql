create table if not exists integration.khen_etfi_core_events (
    id text primary key,
    type text not null, -- noqa: RF04
    occurred_at timestamptz not null,
    data jsonb not null, -- noqa: RF04
    received_at timestamptz not null default now(),
    applied_at timestamptz
);
