create or replace view auth.users_admin_on_meetings (
    uid,
    user_person_id,
    meeting_id,
    allow_record_attendance,
    allow_record_servants_attendance,
    permission_id,
    service_study_year,
    service_gender
) as (
    with approved_users as (
        select
            up.uid,
            p.id as user_person_id
        from auth.users_permissions as up
        left join persons as p on up.uid = p.uid
        where up.permission = 'approved'
    ),

    approved_users_admin_on as (
        select
            uao.uid,
            approved_users.user_person_id,
            uao.permission_id,
            uao.admin_on_service,
            uao.service_study_year,
            uao.service_gender,
            uao.service_allow_record_attendance,
            uao.service_allow_record_servants_attendance,
            uao.admin_on_group,
            uao.group_allow_record_attendance,
            uao.group_allow_record_servants_attendance
        from auth.users_admin_on as uao
        inner join approved_users on uao.uid = approved_users.uid
    ),

    users_global_permissions as (
        select
            permissions.uid,
            approved_users.user_person_id,
            bool_or(permissions.permission = 'readAllData') as read_all_data,
            bool_or(permissions.permission = 'readAllData')
            and bool_or(permissions.permission = 'recordAllAttendance')
                as record_all_attendance,
            bool_or(permissions.permission = 'readAllData')
            and bool_or(
                permissions.permission = 'recordAllServantsAttendance'
            ) as record_all_servants_attendance
        from approved_users
        inner join
            auth.users_permissions as permissions
            on approved_users.uid = permissions.uid
        group by permissions.uid, approved_users.user_person_id
    )

    select
        up.uid,
        up.user_person_id,
        meeting.id as meeting_id,
        up.record_all_attendance,
        up.record_all_servants_attendance,
        null as permission_id,
        null::integer as service_study_year,
        null::boolean as service_gender
    from users_global_permissions as up
    inner join history.meetings as meeting
        on
            up.record_all_attendance
            or up.record_all_servants_attendance

    union all

    select
        uao.uid,
        uao.user_person_id,
        meeting.id as meeting_id,
        uao.service_allow_record_attendance,
        uao.service_allow_record_servants_attendance,
        uao.permission_id,
        uao.service_study_year,
        uao.service_gender
    from history.meetings as meeting
    inner join approved_users_admin_on as uao on meeting.service_id = uao.admin_on_service
    where (
        uao.service_study_year is null
        or meeting.service_study_year is null
        or meeting.service_study_year = uao.service_study_year
    )
    and (
        uao.service_gender is null
        or meeting.service_gender is null
        or meeting.service_gender = uao.service_gender
    )

    union all

    select
        uao.uid,
        uao.user_person_id,
        meeting.id as meeting_id,
        uao.group_allow_record_attendance,
        uao.group_allow_record_servants_attendance,
        uao.permission_id,
        null::integer as service_study_year,
        null::boolean as service_gender
    from approved_users_admin_on as uao
    inner join history.meetings as meeting on uao.admin_on_group = meeting.group_id

);

create or replace view auth.users_recordable_roster (
    "uid",
    meeting_id,
    person_id,
    as_servant
) as
select
    recorder."uid",
    roster.meeting_id,
    roster.person_id,
    roster.as_servant
from auth.users_admin_on_meetings as recorder
inner join history.meeting_roster as roster
    on recorder.meeting_id = roster.meeting_id
where
    (
        roster.as_servant
        and recorder.allow_record_servants_attendance
    )
    or (
        not roster.as_servant
        and recorder.allow_record_attendance
        and (
            recorder.service_study_year is null
            or recorder.service_study_year = roster.study_year_id
        )
        and (
            recorder.service_gender is null
            or recorder.service_gender = roster.gender
        )
    );

create or replace view history.attendance_datetime_limit (
    latest_recordable_datetime
) as
select now() + interval '5 minutes' as latest_recordable_datetime;
