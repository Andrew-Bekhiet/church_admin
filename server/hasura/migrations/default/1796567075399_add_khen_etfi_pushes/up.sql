create table if not exists integration.khen_etfi_pushes (
    id text primary key references integration.khen_etfi_core_events (id) on delete cascade,
    recipients jsonb not null,
    title text not null,
    body text not null,
    code text not null,
    params jsonb not null,
    sent_at timestamptz
);
