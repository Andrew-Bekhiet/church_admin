create or replace view integration.khen_etfi_sync_state_with_refs as
select
    kind,
    ref, -- noqa: RF04
    payload,
    updated_at,
    payload ->> 'person_ref' as person_ref,
    payload ->> 'cohort_ref' as cohort_ref
from integration.khen_etfi_sync_state;
