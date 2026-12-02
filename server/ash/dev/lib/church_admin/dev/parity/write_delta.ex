defmodule ChurchAdmin.Dev.Parity.WriteDelta do
  @moduledoc """
  What one write did to a twin, in a form both twins can be compared in.

  `net/2` folds the row images the capture triggers recorded (`%{table:, op:,
  old:, new:}` in order) into one change per row: its image before the first
  change and after the last, dropping rows that end as they started.
  `normalize/2` turns those into `%{table:, change:, key:, row:}` sorted
  entries: the keys of inserted rows (generated ids, UUIDv4 on Hasura and
  UUIDv7 on Ash) become placeholders wherever they appear, timestamps between the
  probe's start and end become `"<now>"`, and only the columns both twins have are
  kept. `compare/2` lists how two normalized deltas differ.
  """

  @type change :: %{table: String.t(), op: String.t(), old: map() | nil, new: map() | nil}
  @type entry :: %{table: String.t(), change: String.t(), key: String.t(), row: map() | nil}

  @spec net([change()], %{String.t() => [String.t()]}) :: %{
          {String.t(), String.t()} => {map() | nil, map() | nil}
        }
  def net(changes, keys_by_table) do
    changes
    |> Enum.reduce(%{}, fn change, acc ->
      image = change.new || change.old
      row_key = {change.table, row_key(image, Map.get(keys_by_table, change.table))}

      Map.update(acc, row_key, {change.old, change.new}, fn {before, _after} ->
        {before, change.new}
      end)
    end)
    |> Map.reject(fn {_key, {before, after_change}} -> before == after_change end)
  end

  @spec normalize(map(),
          since: DateTime.t(),
          until: DateTime.t(),
          columns: :all | %{String.t() => [String.t()]}
        ) ::
          [entry()]
  def normalize(net, opts) do
    window = {Keyword.fetch!(opts, :since), Keyword.fetch!(opts, :until)}
    columns = Keyword.fetch!(opts, :columns)

    fresh_keys =
      for {{_table, key}, {nil, _after}} <- net,
          part <- String.split(key, "|"),
          into: MapSet.new() do
        part
      end

    placeholders = placeholders(net, fresh_keys, window)

    net
    |> Enum.map(fn {{table, key}, {before, after_change}} ->
      %{
        table: table,
        change: change_kind(before, after_change),
        key: key |> String.split("|") |> Enum.map_join("|", &Map.get(placeholders, &1, &1)),
        row:
          after_change &&
            after_change
            |> keep_columns(table, columns)
            |> mask(fn value -> Map.get(placeholders, value, mask_timestamp(value, window)) end)
      }
    end)
    |> Enum.sort_by(&{&1.table, &1.key})
  end

  @spec compare([entry()], [entry()]) :: [
          %{kind: String.t(), key: String.t(), detail: String.t()}
        ]
  def compare(hasura, ash) do
    hasura_rows = Map.new(hasura, &{"#{&1.table}|#{&1.key}", &1})
    ash_rows = Map.new(ash, &{"#{&1.table}|#{&1.key}", &1})

    only_hasura =
      for {key, entry} <- hasura_rows,
          not Map.has_key?(ash_rows, key),
          do: %{kind: "row_only_in_hasura", key: key, detail: describe(entry)}

    only_ash =
      for {key, entry} <- ash_rows,
          not Map.has_key?(hasura_rows, key),
          do: %{kind: "row_only_in_ash", key: key, detail: describe(entry)}

    differing =
      for {key, entry} <- hasura_rows,
          other = Map.get(ash_rows, key),
          other != nil and other != entry,
          do: %{
            kind: "row_differs",
            key: key,
            detail: "hasura=#{describe(entry)} ash=#{describe(other)}"
          }

    only_hasura ++ only_ash ++ differing
  end

  defp describe(entry), do: "#{entry.change} #{inspect(entry.row)}"

  defp row_key(image, nil), do: image |> Map.to_list() |> Enum.sort() |> inspect()
  defp row_key(image, columns), do: Enum.map_join(columns, "|", &to_string(Map.get(image, &1)))

  defp change_kind(nil, _after), do: "inserted"
  defp change_kind(_before, nil), do: "deleted"
  defp change_kind(_before, _after), do: "updated"

  defp keep_columns(row, _table, :all), do: row

  defp keep_columns(row, table, columns) do
    case Map.fetch(columns, table) do
      {:ok, kept} -> Map.take(row, kept)
      :error -> row
    end
  end

  defp placeholders(net, fresh_keys, window) do
    masked_fresh = fn value ->
      if MapSet.member?(fresh_keys, value), do: "<new>", else: mask_timestamp(value, window)
    end

    net
    |> Enum.filter(fn {_key, {before, _after}} -> is_nil(before) end)
    |> Enum.map(fn {{table, key}, {nil, after_change}} ->
      {table, inspect(mask(after_change, masked_fresh)), key}
    end)
    |> Enum.sort()
    |> Enum.group_by(fn {table, _masked, _key} -> table end, fn {_t, _m, key} -> key end)
    |> Enum.flat_map(fn {table, keys} ->
      keys
      |> Enum.flat_map(&String.split(&1, "|"))
      |> Enum.filter(&MapSet.member?(fresh_keys, &1))
      |> Enum.uniq()
      |> Enum.with_index(1)
      |> Enum.map(fn {value, index} -> {value, "new:#{table}:#{index}"} end)
    end)
    |> Map.new()
  end

  defp mask(value, fun) when is_map(value), do: Map.new(value, fn {k, v} -> {k, mask(v, fun)} end)
  defp mask(value, fun) when is_list(value), do: Enum.map(value, &mask(&1, fun))
  defp mask(value, fun), do: fun.(value)

  defp mask_timestamp(value, {since, until}) when is_binary(value) do
    case DateTime.from_iso8601(value) do
      {:ok, datetime, _offset} ->
        written_during_probe? =
          DateTime.compare(datetime, since) != :lt and DateTime.compare(datetime, until) != :gt

        if written_during_probe?, do: "<now>", else: value

      {:error, _reason} ->
        value
    end
  end

  defp mask_timestamp(value, _window), do: value
end
