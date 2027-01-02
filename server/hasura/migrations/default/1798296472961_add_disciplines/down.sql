lock table public.persons, public.disciplines in access exclusive mode;

do $$
begin
  if exists (select 1 from public.disciplines) then
    raise exception 'Cannot roll back: % discipline(s) recorded, set on % person(s)',
      (select count(*) from public.disciplines),
      (select count(*) from public.persons where discipline_id is not null);
  end if;
end $$;

drop view if exists deleted.persons;

create view deleted.persons as
select
    id,
    name,
    birthdate,
    gender,
    is_shammas,
    shammas_level_id,
    school_id,
    college_id,
    church_id,
    father_id,
    is_student,
    job_id,
    job_description,
    qualification_id,
    person_type_id,
    state_id,
    is_servant,
    notes,
    uid,
    family_id,
    store_id,
    study_year_id,
    color,
    photo_updated_at,
    blurhash,
    national_id,
    work_status,
    martial_status,
    serving_church_id,
    service_type,
    deleted_at,
    deleted_by
from public.persons
where deleted_at is not null;

alter table public.persons
drop column if exists discipline_id;

drop table if exists public.disciplines;

drop domain if exists public.discipline_name;
