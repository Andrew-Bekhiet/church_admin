lock table public.persons in share row exclusive mode;

alter table public.persons disable trigger edit_history;
alter table public.persons disable trigger persons_container_check;
alter table public.persons disable trigger sync_user_with_person;

update public.persons
set
    qualification_id = qualification_splits.old_qualification_id,
    discipline_id = null
from operations.qualification_splits
where
    persons.id = qualification_splits.person_id
    and persons.qualification_id = qualification_splits.new_qualification_id
    and persons.discipline_id = qualification_splits.discipline_id;

set constraints all immediate;

alter table public.persons enable trigger edit_history;
alter table public.persons enable trigger persons_container_check;
alter table public.persons enable trigger sync_user_with_person;

drop table if exists operations.qualification_splits;
