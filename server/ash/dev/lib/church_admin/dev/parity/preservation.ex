defmodule ChurchAdmin.Dev.Parity.Preservation do
  @moduledoc """
  Rule 1 of the parity harness: every table of the snapshot keeps its rows.
  A manifest maps each `schema.table` to its row count and one
  order-independent checksum per column; `manifest!/1` takes one from a
  database and `compare/2` lists how a later manifest of the same database
  differs from the snapshot's.

  Session settings that change how values print as text are pinned, so the
  checksums only move when the values do.
  """

  alias ChurchAdmin.Dev.Parity.Difference

  @type manifest :: %{String.t() => %{String.t() => term()}}

  @pinned_settings [
    "timezone = 'UTC'",
    "datestyle = 'ISO, YMD'",
    "intervalstyle = 'postgres'",
    "extra_float_digits = 3",
    "bytea_output = 'hex'"
  ]

  @tables_sql """
  select n.nspname, c.relname,
         array_agg(a.attname::text order by a.attnum)
  from pg_class c
  join pg_namespace n on n.oid = c.relnamespace
  join pg_attribute a on a.attrelid = c.oid and a.attnum > 0 and not a.attisdropped
  where c.relkind in ('r', 'p')
    and not c.relispartition
    and n.nspname not in ('pg_catalog', 'information_schema', 'hdb_catalog', 'cron', 'topology')
    and n.nspname not like 'pg\\_%'
    and n.nspname not like '\\_timescaledb%'
    and n.nspname not like 'timescaledb%'
    and not exists (
      select from pg_depend d
      where d.classid = 'pg_class'::regclass and d.objid = c.oid and d.deptype = 'e'
    )
  group by n.nspname, c.relname
  """

  @spec manifest!(Ecto.Repo.t()) :: manifest()
  def manifest!(repo) do
    {:ok, manifest} =
      repo.transaction(
        fn ->
          Enum.each(@pinned_settings, &repo.query!("set local #{&1}"))
          %{rows: tables} = repo.query!(@tables_sql)

          Map.new(tables, fn [schema, table, columns] ->
            table_manifest(repo, schema, table, columns)
          end)
        end,
        timeout: :infinity
      )

    manifest
  end

  @spec compare(manifest(), manifest()) :: [Difference.t()]
  def compare(snapshot, migrated) do
    tables = (Map.keys(snapshot) ++ Map.keys(migrated)) |> Enum.uniq() |> Enum.sort()
    Enum.flat_map(tables, &table_differences(&1, snapshot[&1], migrated[&1]))
  end

  defp table_manifest(repo, schema, table, columns) do
    relation = ~s("#{schema}"."#{table}")

    checksums =
      Enum.map_join(columns, ", ", fn column ->
        hashed = ~s{md5(coalesce("#{column}"::text, E'\\\\N'))}
        "md5(coalesce(string_agg(#{hashed}, '' order by #{hashed}), ''))"
      end)

    %{rows: [[rows | column_checksums]]} =
      repo.query!("select count(*), #{checksums} from #{relation}", [], timeout: :infinity)

    {"#{schema}.#{table}",
     %{"rows" => rows, "columns" => columns |> Enum.zip(column_checksums) |> Map.new()}}
  end

  defp table_differences(table, nil, _migrated), do: [difference(table, "table_added")]
  defp table_differences(table, _snapshot, nil), do: [difference(table, "table_dropped")]

  defp table_differences(table, snapshot, migrated) do
    rows =
      if snapshot["rows"] == migrated["rows"],
        do: [],
        else: [
          difference(table, "row_count_differs",
            detail: "before=#{snapshot["rows"]} after=#{migrated["rows"]}"
          )
        ]

    before_columns = snapshot["columns"]
    after_columns = migrated["columns"]
    columns = (Map.keys(before_columns) ++ Map.keys(after_columns)) |> Enum.uniq() |> Enum.sort()

    rows ++
      Enum.flat_map(columns, fn column ->
        case {Map.fetch(before_columns, column), Map.fetch(after_columns, column)} do
          {:error, {:ok, _}} -> [difference(table, "column_added", key: column)]
          {{:ok, _}, :error} -> [difference(table, "column_dropped", key: column)]
          {{:ok, same}, {:ok, same}} -> []
          {{:ok, _}, {:ok, _}} -> [difference(table, "column_values_differ", key: column)]
        end
      end)
  end

  defp difference(table, kind, fields \\ []),
    do: struct!(Difference, [rule: "preservation", subject: table, kind: kind] ++ fields)
end
