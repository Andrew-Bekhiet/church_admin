create domain public.discipline_name as text
constraint discipline_name_not_blank_and_trimmed_check check (value <> '' and value = btrim(value));

create table if not exists public.disciplines (
    id uuid not null default uuidv7() primary key,
    "name" public.discipline_name not null,
    constraint disciplines_name_key unique ("name")
);

alter table public.persons
add column if not exists discipline_id uuid
constraint persons_discipline_id_fkey references public.disciplines (id)
on update restrict on delete restrict deferrable initially deferred;

create or replace view deleted.persons as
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
    deleted_by,
    discipline_id
from public.persons
where deleted_at is not null;
