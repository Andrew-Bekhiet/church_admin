insert into auth.user_types (name)
values ('migration_bot')
on conflict (name) do nothing;

-- Existing confession and kodas history names this uid as its recorder.
insert into auth.users_data ("uid", name, auth_id, user_type)
select
    '00000000-0000-0000-0000-000000000000' as "uid",
    'ترحيل البيانات' as "name",
    'non-human:migration_bot' as auth_id,
    'migration_bot' as user_type
where not exists (
    select 1 from auth.users_data
    where user_type = 'migration_bot'
);
