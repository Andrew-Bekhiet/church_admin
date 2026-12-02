lock table integration.khen_etfi_core_events in access exclusive mode;

do $$
begin
  if exists (select 1 from integration.khen_etfi_core_events) then
    raise exception 'Cannot roll back: % message(s) from Khen Etfi were already received',
      (select count(*) from integration.khen_etfi_core_events);
  end if;
end $$;

drop table if exists integration.khen_etfi_core_events;
