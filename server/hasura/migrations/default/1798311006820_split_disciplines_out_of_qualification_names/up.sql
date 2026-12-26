lock table public.persons, public.qualifications, public.disciplines in share row exclusive mode;

create table if not exists operations.persons_with_split_qualification (
    person_id uuid primary key references public.persons (id) on update cascade on delete cascade,
    old_qualification_id uuid not null references public.qualifications (id) on update restrict on delete restrict,
    new_qualification_id uuid not null references public.qualifications (id) on update restrict on delete restrict,
    discipline_id uuid not null references public.disciplines (id) on update restrict on delete restrict
);

create temporary table qualification_name_parts on commit drop as
select
    qualifications.id as old_qualification_id,
    split.parts[1] as qualification_name,
    split.parts[2] as discipline_name
from public.qualifications
cross join lateral regexp_match(qualifications.name, '^\s*(\S.*?)\s+[-‐‑‒–—―−﹣－ـ]+\s+(\S.*?)\s*$') as split (parts)
where split.parts is not null;

insert into public.qualifications ("name")
select distinct qualification_name from qualification_name_parts
on conflict ("name") do nothing;

insert into public.disciplines ("name", qualification_id)
select distinct
    qualification_name_parts.discipline_name,
    qualifications.id
from qualification_name_parts
inner join public.qualifications on qualification_name_parts.qualification_name = qualifications.name
on conflict on constraint disciplines_name_qualification_id_college_id_key do nothing;

insert into operations.persons_with_split_qualification (
    person_id, old_qualification_id, new_qualification_id, discipline_id
)
select
    persons.id as person_id,
    qualification_name_parts.old_qualification_id,
    qualifications.id as new_qualification_id,
    disciplines.id as discipline_id
from public.persons
inner join qualification_name_parts
    on persons.qualification_id = qualification_name_parts.old_qualification_id
inner join public.qualifications on qualification_name_parts.qualification_name = qualifications.name
inner join public.disciplines
    on
        qualification_name_parts.discipline_name = disciplines.name
        and qualifications.id = disciplines.qualification_id
        and disciplines.college_id is null
where
    persons.discipline_id is null
    and persons.work_status is distinct from 'student';

alter table public.persons disable trigger edit_history;
alter table public.persons disable trigger persons_container_check;
alter table public.persons disable trigger sync_user_with_person;

update public.persons
set
    qualification_id = persons_with_split_qualification.new_qualification_id,
    discipline_id = persons_with_split_qualification.discipline_id
from operations.persons_with_split_qualification
where persons.id = persons_with_split_qualification.person_id;

set constraints all immediate;

alter table public.persons enable trigger edit_history;
alter table public.persons enable trigger persons_container_check;
alter table public.persons enable trigger sync_user_with_person;
