defmodule ChurchAdmin.Dev.Parity.Preservation do
  @moduledoc """
  Rule 1 of the parity harness: every table of the snapshot keeps its rows.
  A manifest maps each `schema.table` to its row count, one
  order-independent checksum per column and one over whole rows (plus, per
  column, one over rows without that column, so a table that loses one column
  can still be compared row by row). `manifest!/1` takes the snapshot's;
  `manifest!/2` takes a later one whose row checksum covers the snapshot's
  columns, and `compare/2` lists how it differs from the snapshot's.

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

  @spec manifest!(Ecto.Repo.t(), manifest() | nil) :: manifest()
  def manifest!(repo, snapshot \\ nil) do
    {:ok, manifest} =
      repo.transaction(
        fn ->
          Enum.each(@pinned_settings, &repo.query!("set local #{&1}"))
          %{rows: tables} = repo.query!(@tables_sql)

          Map.new(tables, fn [schema, table, columns] ->
            table_manifest(repo, schema, table, columns, snapshot)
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

  defp table_manifest(repo, schema, table, columns, snapshot) do
    relation = ~s("#{schema}"."#{table}")
    name = "#{schema}.#{table}"
    row_sets = row_checksum_sets(name, columns, snapshot)

    aggregates =
      Enum.map(columns, &aggregate_checksum(text_of(&1))) ++
        Enum.map(row_sets, fn {_label, row_columns} ->
          aggregate_checksum(row_text(row_columns))
        end)

    %{rows: [[rows | checksums]]} =
      repo.query!("select count(*), #{Enum.join(aggregates, ", ")} from #{relation}", [],
        timeout: :infinity
      )

    {column_checksums, row_checksums} = Enum.split(checksums, length(columns))

    {name,
     Map.merge(
       %{"rows" => rows, "columns" => columns |> Enum.zip(column_checksums) |> Map.new()},
       row_entries(row_sets, row_checksums, columns, snapshot)
     )}
  end

  defp row_checksum_sets(_name, columns, nil),
    do: [{:all, columns} | for(column <- columns, do: {{:without, column}, columns -- [column]})]

  defp row_checksum_sets(name, columns, snapshot) do
    case snapshot[name] do
      %{"column_order" => order} -> [{:over_snapshot, Enum.filter(order, &(&1 in columns))}]
      _added_table -> []
    end
  end

  defp row_entries(row_sets, row_checksums, columns, nil) do
    by_label = row_sets |> Enum.map(&elem(&1, 0)) |> Enum.zip(row_checksums) |> Map.new()

    %{
      "column_order" => columns,
      "row_checksum" => by_label[:all],
      "row_checksum_without" => Map.new(columns, &{&1, by_label[{:without, &1}]})
    }
  end

  defp row_entries([{:over_snapshot, _row_columns}], [checksum], _columns, _snapshot),
    do: %{"row_checksum_over_snapshot" => checksum}

  defp row_entries([], [], _columns, _snapshot), do: %{}

  defp text_of(column), do: ~s{coalesce("#{column}"::text, E'\\\\N')}

  defp row_text([]), do: "''"
  defp row_text(columns), do: "concat_ws(E'\\x1f', #{Enum.map_join(columns, ", ", &text_of/1)})"

  defp aggregate_checksum(text) do
    hashed = "md5(#{text})"
    "md5(coalesce(string_agg(#{hashed}, '' order by #{hashed}), ''))"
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
      row_differences(table, snapshot, migrated) ++
      Enum.flat_map(columns, fn column ->
        case {Map.fetch(before_columns, column), Map.fetch(after_columns, column)} do
          {:error, {:ok, _}} -> [difference(table, "column_added", key: column)]
          {{:ok, _}, :error} -> [difference(table, "column_dropped", key: column)]
          {{:ok, same}, {:ok, same}} -> []
          {{:ok, _}, {:ok, _}} -> [difference(table, "column_values_differ", key: column)]
        end
      end)
  end

  defp row_differences(table, %{"row_checksum" => all} = snapshot, %{
         "row_checksum_over_snapshot" => migrated_rows,
         "columns" => migrated_columns
       }) do
    missing = snapshot["column_order"] -- Map.keys(migrated_columns)

    expected =
      case missing do
        [] -> {:ok, all}
        [dropped] -> {:ok, snapshot["row_checksum_without"][dropped]}
        _several -> :not_comparable
      end

    case expected do
      {:ok, ^migrated_rows} ->
        []

      {:ok, _other} ->
        [difference(table, "rows_differ")]

      :not_comparable ->
        [difference(table, "rows_not_comparable", detail: "dropped #{Enum.join(missing, ", ")}")]
    end
  end

  defp row_differences(_table, _snapshot, _migrated), do: []

  defp difference(table, kind, fields \\ []),
    do: struct!(Difference, [rule: "preservation", subject: table, kind: kind] ++ fields)
end
