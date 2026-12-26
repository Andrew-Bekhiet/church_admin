lock table public.persons in share row exclusive mode;

do $$
declare
  edited_since_split constant bigint := (
    select count(*)
    from operations.persons_with_split_qualification as splits
    inner join public.persons on splits.person_id = persons.id
    where
      persons.qualification_id is distinct from splits.new_qualification_id
      or persons.discipline_id is distinct from splits.discipline_id
  );
begin
  if edited_since_split > 0 then
    raise exception 'Cannot roll back: % split person(s) were edited since. Review them, then delete their rows from operations.persons_with_split_qualification', edited_since_split;
  end if;
end $$;

alter table public.persons disable trigger edit_history;
alter table public.persons disable trigger persons_container_check;
alter table public.persons disable trigger sync_user_with_person;

update public.persons
set
    qualification_id = persons_with_split_qualification.old_qualification_id,
    discipline_id = null
from operations.persons_with_split_qualification
where persons.id = persons_with_split_qualification.person_id;

set constraints all immediate;

alter table public.persons enable trigger edit_history;
alter table public.persons enable trigger persons_container_check;
alter table public.persons enable trigger sync_user_with_person;

drop table if exists operations.persons_with_split_qualification;
