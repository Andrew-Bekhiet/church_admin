create extension if not exists btree_gist;

alter table auth.users_admin_on
add constraint users_admin_on_whole_service_excludes_its_study_years
exclude using gist (
    uid with =,
    admin_on_service with =,
    (service_study_year is null) with <>
) where (admin_on_service is not null);
