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
left join auth.users_admin_on as scope
    on recorder.permission_id = scope.permission_id
where
    (
        roster.as_servant
        and recorder.allow_record_servants_attendance
    )
    or (
        not roster.as_servant
        and recorder.allow_record_attendance
        and (
            scope.admin_on_service is null
            or (
                (
                    scope.service_study_year is null
                    or scope.service_study_year = roster.study_year_id
                )
                and (
                    scope.service_gender is null
                    or scope.service_gender = roster.gender
                )
            )
        )
    );

create or replace view history.attendance_datetime_limit (
    latest_recordable_datetime
) as
select now() + interval '5 minutes' as latest_recordable_datetime;
