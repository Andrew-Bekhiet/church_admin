\pset footer off
select version();

select
    datname,
    datlocprovider,
    datcollate,
    datlocale,
    datcollversion,
    pg_database_collation_actual_version(oid) as actual_collversion
from pg_database
where datallowconn
order by datname;

select
    collname,
    collprovider,
    collversion,
    pg_collation_actual_version(oid) as actual_collversion
from pg_collation
where collnamespace <> 'pg_catalog'::regnamespace
order by collname;

select
    extname,
    extversion
from pg_extension
order by extname;

select
    jobname,
    schedule,
    command,
    database,
    active
from cron.job
order by jobname;

select
    coalesce(r.rolname, '(all roles)') as role,
    coalesce(d.datname, '(all databases)') as database,
    s.setconfig
from pg_db_role_setting as s
left join pg_roles as r on s.setrole = r.oid
left join pg_database as d on s.setdatabase = d.oid
order by 1, 2;

select current_setting('shared_preload_libraries') as shared_preload_libraries;
