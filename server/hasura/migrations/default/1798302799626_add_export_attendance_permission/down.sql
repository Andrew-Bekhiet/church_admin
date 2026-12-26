lock table auth.users_admin_on in access exclusive mode;
lock table auth.users_permissions in share row exclusive mode;

do $$
declare
    v_grants integer;
begin
    select
        (
            select count(*) from auth.users_admin_on
            where
                coalesce(service_allow_export_attendance, false)
                or coalesce(group_allow_export_attendance, false)
        )
        + (
            select count(*) from auth.users_permissions
            where permission = 'exportAllAttendance'
        )
    into v_grants;

    if v_grants > 0 then
        raise exception 'Cannot roll back: % grant(s) of exporting attendance remain', v_grants;
    end if;
end
$$;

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

alter table auth.users_admin_on
drop constraint if exists users_admin_on_service_export_attendance_needs_service_check,
drop constraint if exists users_admin_on_group_export_attendance_needs_group_check;

alter table auth.users_admin_on
drop column if exists service_allow_export_attendance,
drop column if exists group_allow_export_attendance;

delete from auth.permissions
where name = 'exportAllAttendance';
