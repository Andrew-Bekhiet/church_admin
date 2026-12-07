lock table integration.khen_etfi_sync_state in access exclusive mode;

do $$
begin
  if exists (select 1 from integration.khen_etfi_sync_state) then
    raise exception 'Cannot roll back: % record(s) were already sent to Khen Etfi',
      (select count(*) from integration.khen_etfi_sync_state);
  end if;
end $$;

drop table if exists integration.khen_etfi_sync_state;

drop domain if exists integration.khen_etfi_sync_kind;

drop schema if exists integration;
