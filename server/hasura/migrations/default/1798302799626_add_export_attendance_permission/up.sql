insert into auth.permissions (name)
values ('exportAllAttendance')
on conflict (name) do nothing;

-- enforce_permission_grant_level lets nobody grant a permission they do not
-- hold, so the servants who manage every account start with this one.
insert into auth.users_permissions (uid, permission)
select
    manager.uid,
    'exportAllAttendance' as permission
from auth.users_permissions as manager
inner join auth.users_permissions as approval
    on manager.uid = approval.uid and approval.permission = 'approved'
inner join auth.users_data as manager_data
    on manager.uid = manager_data.uid and manager_data.user_type = 'human'
where manager.permission = 'manageAllUsers'
on conflict (uid, permission) do nothing;

alter table auth.users_admin_on
add column if not exists service_allow_export_attendance boolean null,
add column if not exists group_allow_export_attendance boolean null;

alter table auth.users_admin_on
add constraint users_admin_on_service_export_attendance_needs_service_check
check (
    not coalesce(service_allow_export_attendance, false)
    or admin_on_service is not null
) not valid,
add constraint users_admin_on_group_export_attendance_needs_group_check
check (
    not coalesce(group_allow_export_attendance, false)
    or admin_on_group is not null
) not valid;

create or replace function auth.enforce_admin_on_grant_level()
returns trigger
language plpgsql
security definer
as $$
declare
    granter uuid := nullif(
        current_setting('hasura.user', true)::json ->> 'x-hasura-user-id', ''
    )::uuid;
begin
    if granter is null then
        return new;
    end if;

    -- Global user managers may delegate any scope.
    if exists (
        select 1 from auth.users_permissions up
        where up.uid = granter and up.permission = 'manageAllUsers'
    ) then
        return new;
    end if;

    if new.admin_on_service is not null then
        if not exists (
            select 1
            from auth.users_admin_on g
            where g.uid = granter
                and g.admin_on_service = new.admin_on_service
                and coalesce(g.service_admin_on_users, false)
                and (g.service_study_year is null
                    or g.service_study_year = new.service_study_year)
                and (g.service_gender is null
                    or g.service_gender = new.service_gender)
                and (coalesce(g.service_allow_edit, false)
                    or not coalesce(new.service_allow_edit, false))
                and (coalesce(g.service_allow_export, false)
                    or not coalesce(new.service_allow_export, false))
                and (coalesce(g.service_allow_export_attendance, false)
                    or not coalesce(new.service_allow_export_attendance, false))
                and (coalesce(g.service_allow_record_attendance, false)
                    or not coalesce(new.service_allow_record_attendance, false))
                and (coalesce(g.service_allow_record_servants_attendance, false)
                    or not coalesce(new.service_allow_record_servants_attendance, false))
                and (coalesce(g.service_write_related_families, false)
                    or not coalesce(new.service_write_related_families, false))
                and (coalesce(g.service_admin_on_users, false)
                    or not coalesce(new.service_admin_on_users, false))
        ) then
            raise exception 'Cannot grant service scope beyond your own authority'
                using errcode = '42501';
        end if;
    end if;

    if new.admin_on_group is not null then
        if not exists (
            select 1
            from auth.users_admin_on g
            where g.uid = granter
                and g.admin_on_group = new.admin_on_group
                and coalesce(g.group_admin_on_users, false)
                and (coalesce(g.group_allow_edit, false)
                    or not coalesce(new.group_allow_edit, false))
                and (coalesce(g.group_allow_export, false)
                    or not coalesce(new.group_allow_export, false))
                and (coalesce(g.group_allow_export_attendance, false)
                    or not coalesce(new.group_allow_export_attendance, false))
                and (coalesce(g.group_allow_record_attendance, false)
                    or not coalesce(new.group_allow_record_attendance, false))
                and (coalesce(g.group_allow_record_servants_attendance, false)
                    or not coalesce(new.group_allow_record_servants_attendance, false))
                and (coalesce(g.group_write_related_families, false)
                    or not coalesce(new.group_write_related_families, false))
                and (coalesce(g.group_admin_on_users, false)
                    or not coalesce(new.group_admin_on_users, false))
        ) then
            raise exception 'Cannot grant group scope beyond your own authority'
                using errcode = '42501';
        end if;
    end if;

    if new.admin_on_area is not null then
        if not exists (
            select 1
            from auth.users_admin_on g
            where g.uid = granter
                and g.admin_on_area = new.admin_on_area
                and coalesce(g.area_admin_on_users, false)
                and (coalesce(g.area_allow_edit, false)
                    or not coalesce(new.area_allow_edit, false))
                and (coalesce(g.area_allow_export, false)
                    or not coalesce(new.area_allow_export, false))
                and (coalesce(g.area_admin_on_users, false)
                    or not coalesce(new.area_admin_on_users, false))
        ) then
            raise exception 'Cannot grant area scope beyond your own authority'
                using errcode = '42501';
        end if;
    end if;

    return new;
end;
$$;
