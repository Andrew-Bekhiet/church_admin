create domain public.discipline_name as text
constraint discipline_name_not_blank_and_trimmed_check check (value <> '' and value = btrim(value));

create table if not exists public.disciplines (
    id uuid not null default uuidv7() primary key,
    "name" public.discipline_name not null,
    qualification_id uuid references public.qualifications (id) on update restrict on delete restrict,
    college_id uuid references public.colleges (id) on update restrict on delete restrict,
    constraint disciplines_linked_to_qualification_or_college_check
    check (num_nonnulls(qualification_id, college_id) > 0),
    constraint disciplines_name_qualification_id_college_id_key
    unique nulls not distinct ("name", qualification_id, college_id)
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
