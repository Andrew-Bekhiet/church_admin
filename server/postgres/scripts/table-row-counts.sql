\pset tuples_only on
\pset format unaligned
\pset fieldsep '\t'
select
    format('%I.%I', table_schema, table_name),
    (xpath(
        '/row/c/text()',
        query_to_xml(
            format('select count(*) as c from %I.%I', table_schema, table_name),
            false,
            true,
            ''
        )
    ))[1]::text
from information_schema.tables
where
    table_type = 'BASE TABLE'
    and table_schema not in ('pg_catalog', 'information_schema')
order by 1;
