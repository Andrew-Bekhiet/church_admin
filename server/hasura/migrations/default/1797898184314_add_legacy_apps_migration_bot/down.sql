lock table auth.users_data in access exclusive mode;

do $$
begin
  if exists (
    select 1 from auth.users_data as account
    where
      account.user_type = 'legacy_apps_migration_bot'
      and (
        exists (select 1 from history.confession_history where recorded_by = account.uid)
        or exists (select 1 from history.kodas_history where recorded_by = account.uid)
        or exists (select 1 from history.attendance_history where recorded_by = account.uid)
        or exists (select 1 from history.edit_history where recorded_by = account.uid)
      )
  ) then
    raise exception 'Cannot roll back: the legacy apps migration bot has recorded confessions, communions, attendance or edits';
  end if;

  if exists (
    select 1 from auth.users_data as account
    where
      account.user_type = 'legacy_apps_migration_bot'
      and (
        exists (select 1 from auth.users_permissions where "uid" = account.uid)
        or exists (select 1 from auth.users_admin_on where "uid" = account.uid)
        or exists (select 1 from public.persons where "uid" = account.uid)
        or exists (select 1 from public.users_fcm_tokens where "uid" = account.uid)
      )
  ) then
    raise exception 'Cannot roll back: the legacy apps migration bot holds permissions, admin scopes or FCM tokens, or is linked to a person';
  end if;
end $$;

delete from auth.users_data
where user_type = 'legacy_apps_migration_bot';

delete from auth.user_types
where name = 'legacy_apps_migration_bot';
