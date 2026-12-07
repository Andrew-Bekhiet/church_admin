create schema if not exists integration;

do $$
begin
  if not exists (
    select 1 from pg_type
    where typnamespace = 'integration'::regnamespace and typname = 'khen_etfi_sync_kind'
  ) then
    create domain integration.khen_etfi_sync_kind as text
    constraint khen_etfi_sync_kind_is_person_cohort_user_or_assignment_check
    check (value in ('person', 'cohort', 'user', 'assignment'));
  end if;
end $$;

create table if not exists integration.khen_etfi_sync_state (
    kind integration.khen_etfi_sync_kind not null,
    ref text not null, -- noqa: RF04
    payload jsonb not null,
    updated_at timestamptz not null,
    primary key (kind, ref)
);

create index if not exists khen_etfi_sync_state_person_ref_idx
on integration.khen_etfi_sync_state (kind, (payload ->> 'person_ref'));

create index if not exists khen_etfi_sync_state_cohort_ref_idx
on integration.khen_etfi_sync_state (kind, (payload ->> 'cohort_ref'));
