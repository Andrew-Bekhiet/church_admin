insert into auth.user_types (name)
values ('khen_etfi_bot')
on conflict (name) do nothing;

insert into auth.users_data (name, auth_id, user_type)
select
    'تحديثات من خين اتفي' as "name",
    'non-human:khen_etfi_bot' as auth_id,
    'khen_etfi_bot' as user_type
where not exists (
    select 1 from auth.users_data
    where user_type = 'khen_etfi_bot'
);
