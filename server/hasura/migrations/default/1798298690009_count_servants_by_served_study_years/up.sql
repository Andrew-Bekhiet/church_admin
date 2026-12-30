create or replace view history.meeting_servant_scopes (
    meeting_id,
    person_id,
    served_study_years,
    study_years_of_served_males,
    study_years_of_served_females
) as
with service_servants as (
    select
        m.id as meeting_id,
        p.id as person_id,
        bool_or(uao.service_study_year is null) as serves_whole_service,
        array_agg(
            distinct uao.service_study_year
            order by uao.service_study_year asc
        ) as study_years,
        array_agg(
            distinct uao.service_study_year
            order by uao.service_study_year asc
        ) filter (
            where
            uao.service_gender is distinct from false
            and m.service_gender is distinct from false
        )
            as study_years_of_males,
        array_agg(
            distinct uao.service_study_year
            order by uao.service_study_year asc
        ) filter (
            where
            uao.service_gender is distinct from true
            and m.service_gender is distinct from true
        )
            as study_years_of_females
    from history.meetings as m
    inner join auth.users_admin_on as uao on m.service_id = uao.admin_on_service
    inner join public.persons as p on uao.uid = p.uid
    where
        (
            uao.service_study_year is null
            or m.service_study_year is null
            or uao.service_study_year = m.service_study_year
        )
        and (
            uao.service_gender is null
            or m.service_gender is null
            or uao.service_gender = m.service_gender
        )
    group by m.id, p.id
)

select
    m.id as meeting_id,
    p.id as person_id,
    '{}'::integer [] as served_study_years,
    '{}'::integer [] as study_years_of_served_males,
    '{}'::integer [] as study_years_of_served_females
from history.meetings as m
inner join auth.users_admin_on as uao on m.group_id = uao.admin_on_group
inner join public.persons as p on uao.uid = p.uid

union all

select
    meeting_id,
    person_id,
    case
        when serves_whole_service then '{}'::integer [] else study_years
    end as served_study_years,
    case
        when serves_whole_service then '{}'::integer []
        else coalesce(study_years_of_males, '{}'::integer [])
    end as study_years_of_served_males,
    case
        when serves_whole_service then '{}'::integer []
        else coalesce(study_years_of_females, '{}'::integer [])
    end as study_years_of_served_females
from service_servants;

create or replace view history.meeting_roster (
    meeting_id,
    person_id,
    as_servant,
    service_id,
    group_id,
    name,
    gender,
    study_year_id,
    study_year_name,
    color,
    photo_updated_at,
    blurhash,
    phones,
    served_study_years,
    study_years_of_served_males,
    study_years_of_served_females
) as
with served_in_groups as (
    select
        m.id as meeting_id,
        p.id as person_id,
        false as as_servant,
        m.service_id,
        m.group_id,
        p.name,
        p.gender,
        p.study_year_id,
        p.color,
        p.photo_updated_at,
        p.blurhash,
        null::integer [] as served_study_years,
        null::integer [] as study_years_of_served_males,
        null::integer [] as study_years_of_served_females
    from history.meetings as m
    inner join public.persons_groups as pg on m.group_id = pg.group_id
    inner join public.persons as p on pg.person_id = p.id
    where
        m.group_id is not null
        and m.is_archived is false
        and m.audience <> 'onlyServants'::history.meeting_audience
        and p.deleted_at is null
),

served_in_services as (
    select
        m.id as meeting_id,
        p.id as person_id,
        false as as_servant,
        m.service_id,
        m.group_id,
        p.name,
        p.gender,
        p.study_year_id,
        p.color,
        p.photo_updated_at,
        p.blurhash,
        null::integer [] as served_study_years,
        null::integer [] as study_years_of_served_males,
        null::integer [] as study_years_of_served_females
    from history.meetings as m
    inner join public.persons_services as ps on m.service_id = ps.service_id
    inner join public.persons as p on ps.person_id = p.id
    where
        m.service_id is not null
        and m.is_archived is false
        and m.audience <> 'onlyServants'::history.meeting_audience
        and p.deleted_at is null
        and (
            m.service_study_year is null
            or m.service_study_year = p.study_year_id
        )
        and (
            m.service_gender is null
            or m.service_gender = p.gender
        )
),

servants as (
    select
        mss.meeting_id,
        mss.person_id,
        true as as_servant,
        m.service_id,
        m.group_id,
        p.name,
        p.gender,
        p.study_year_id,
        p.color,
        p.photo_updated_at,
        p.blurhash,
        mss.served_study_years,
        mss.study_years_of_served_males,
        mss.study_years_of_served_females
    from history.meeting_servant_scopes as mss
    inner join history.meetings as m on mss.meeting_id = m.id
    inner join public.persons as p on mss.person_id = p.id
    where
        m.is_archived is false
        and m.audience <> 'onlyPersons'::history.meeting_audience
        and p.deleted_at is null
),

roster as (
    select * from served_in_groups
    union all
    select * from served_in_services
    union all
    select * from servants
)

-- `create or replace view` can only append columns
select -- noqa: ST06
    r.meeting_id,
    r.person_id,
    r.as_servant,
    r.service_id,
    r.group_id,
    r.name,
    r.gender,
    r.study_year_id::integer as study_year_id,
    sy.name as study_year_name,
    r.color,
    r.photo_updated_at,
    r.blurhash,
    coalesce(
        (
            select
                array_agg(
                    best_source.phone
                    order by
                        best_source.source_rank asc,
                        best_source.created_at asc,
                        best_source.id asc
                )
            from (
                select distinct on (candidate.phone)
                    candidate.phone,
                    candidate.source_rank,
                    candidate.created_at,
                    candidate.id
                from (
                    select
                        own.phone::text as phone,
                        case when own.is_main_phone then 0 else 1 end
                            as source_rank,
                        own.created_at,
                        own.id
                    from public.contacts as own
                    where own.person_id = r.person_id

                    union all

                    select
                        unclaimed.phone::text as phone,
                        2 as source_rank,
                        unclaimed.created_at,
                        unclaimed.id
                    from public.contacts as unclaimed
                    inner join public.person_types as unclaimed_type
                        on unclaimed.person_type_id = unclaimed_type.id
                    where
                        unclaimed.family_id = roster_person.family_id
                        and unclaimed_type.is_family_admin

                    union all

                    select
                        claimed.phone::text as phone,
                        2 as source_rank,
                        claimed.created_at,
                        claimed.id
                    from public.persons as family_admin
                    inner join public.person_types as family_admin_type
                        on family_admin.person_type_id = family_admin_type.id
                    inner join public.contacts as claimed
                        on family_admin.id = claimed.person_id
                    where
                        family_admin.family_id = roster_person.family_id
                        and family_admin.deleted_at is null
                        and family_admin_type.is_family_admin
                ) as candidate
                order by
                    candidate.phone asc,
                    candidate.source_rank asc,
                    candidate.created_at asc,
                    candidate.id asc
            ) as best_source
        ),
        '{}'::text []
    ) as phones,
    r.served_study_years,
    r.study_years_of_served_males,
    r.study_years_of_served_females
from roster as r
left join public.study_years as sy on r.study_year_id = sy."order"
inner join public.persons as roster_person on r.person_id = roster_person.id;

create or replace view history.meeting_days (
    meeting_id,
    day,
    study_year_id,
    gender,
    persons_count,
    servants_count,
    total_count,
    served_study_years,
    study_years_of_served_males,
    study_years_of_served_females
) as
with attendees as (
    select
        ah.meeting_id,
        ah.day,
        ah.as_servant,
        p.study_year_id,
        p.gender,
        case
            when ah.as_servant
                then coalesce(mss.served_study_years, '{}'::integer [])
        end as served_study_years,
        case
            when ah.as_servant
                then coalesce(mss.study_years_of_served_males, '{}'::integer [])
        end as study_years_of_served_males,
        case
            when ah.as_servant
                then
                    coalesce(mss.study_years_of_served_females, '{}'::integer [])
        end as study_years_of_served_females
    from history.attendance_history as ah
    inner join public.persons as p on ah.person_id = p.id
    left join history.meeting_servant_scopes as mss
        on
            ah.as_servant
            and ah.meeting_id = mss.meeting_id
            and ah.person_id = mss.person_id
)

select
    meeting_id,
    day,
    study_year_id,
    gender,
    (count(*) filter (where as_servant is false))::integer as persons_count,
    (count(*) filter (where as_servant is true))::integer as servants_count,
    count(*)::integer as total_count,
    served_study_years,
    study_years_of_served_males,
    study_years_of_served_females
from attendees
group by
    meeting_id,
    day,
    study_year_id,
    gender,
    served_study_years,
    study_years_of_served_males,
    study_years_of_served_females;
