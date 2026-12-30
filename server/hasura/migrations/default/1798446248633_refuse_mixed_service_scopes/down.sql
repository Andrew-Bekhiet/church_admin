alter table auth.users_admin_on
drop constraint if exists users_admin_on_whole_service_excludes_its_study_years;

drop extension if exists btree_gist;
