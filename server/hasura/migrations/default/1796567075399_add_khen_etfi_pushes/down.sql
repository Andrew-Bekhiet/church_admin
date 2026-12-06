lock table integration.khen_etfi_pushes in access exclusive mode;

do $$
begin
  if exists (select 1 from integration.khen_etfi_pushes) then
    raise exception 'Cannot roll back: % push(es) from Khen Etfi were already received',
      (select count(*) from integration.khen_etfi_pushes);
  end if;
end $$;

drop table if exists integration.khen_etfi_pushes;
