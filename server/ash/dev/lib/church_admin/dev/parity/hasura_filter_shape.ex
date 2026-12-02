defmodule ChurchAdmin.Dev.Parity.HasuraFilterShape do
  @moduledoc """
  The facts about master's Hasura `where` that decide a known rule 3
  difference class, read from the filter and Hasura's own schema rather than
  from case names, so expected entries match the shape that causes a
  difference wherever it shows up:

  - `"empty comparison on a column"`: `{}` on a scalar column, which Hasura
    treats as true (class B; master's multi-select filter sends it when it has
    no value).
  - `"negated inside a to-many relationship"` / `"negated inside to-one
    relationships"`: a `_nin` or `_nilike` below relationships, which Hasura
    reads as "some related row is another one" (class N).
  - `"date-only bound on a timestamp"`: a `YYYY-MM-DD` bound on a timestamptz
    column, which Postgres reads as UTC midnight (class K).

  `schema` is `%{input_fields: %{bool_exp_type => %{field => input_type}},
  to_many: MapSet of {bool_exp_type, field}}`, built from Hasura's
  introspection by `schema_from_introspection/1`.
  """

  @negations ~w(_nin _nilike)
  @logical ~w(_and _or)

  @type schema :: %{input_fields: %{String.t() => map()}, to_many: MapSet.t()}

  @spec facts([map()] | map(), String.t(), schema()) :: [String.t()]
  def facts(where, root_type, schema) do
    where
    |> List.wrap()
    |> Enum.flat_map(&walk(&1, root_type, [], schema))
    |> Enum.uniq()
    |> Enum.sort()
  end

  @doc """
  Builds the schema `facts/3` reads from the `types` of an introspection
  answer (`__schema { types { name fields { name type } inputFields { name
  type } } }`, each type nested three `ofType`s deep). A relationship is
  to-many when its field on the object type (the bool_exp type's name without
  `BoolExp`) is a list.
  """
  @spec schema_from_introspection([map()]) :: schema()
  def schema_from_introspection(types) do
    input_fields =
      for %{"name" => name, "inputFields" => [_ | _] = fields} <- types,
          String.ends_with?(name, "BoolExp"),
          into: %{},
          do: {name, Map.new(fields, &{&1["name"], named(&1["type"])})}

    to_many =
      for %{"name" => name, "fields" => [_ | _] = fields} <- types,
          field <- fields,
          list?(field["type"]),
          into: MapSet.new(),
          do: {name <> "BoolExp", field["name"]}

    %{input_fields: input_fields, to_many: to_many}
  end

  defp walk(node, type, cardinalities, schema) when is_map(node) do
    Enum.flat_map(node, fn {field, value} ->
      field_type = get_in(schema.input_fields, [type, field])

      cond do
        field in @logical ->
          value |> List.wrap() |> Enum.flat_map(&walk(&1, type, cardinalities, schema))

        field == "_not" ->
          walk(value, type, cardinalities, schema)

        is_nil(field_type) ->
          []

        String.ends_with?(field_type, "ComparisonExp") ->
          comparison_facts(value, field_type, cardinalities)

        String.ends_with?(field_type, "BoolExp") ->
          cardinality =
            if MapSet.member?(schema.to_many, {type, field}), do: :many, else: :one

          walk(value, field_type, [cardinality | cardinalities], schema)

        true ->
          []
      end
    end)
  end

  defp walk(_node, _type, _cardinalities, _schema), do: []

  defp comparison_facts(comparison, _type, _cardinalities) when comparison == %{},
    do: ["empty comparison on a column"]

  defp comparison_facts(comparison, type, cardinalities) when is_map(comparison) do
    negated? = Enum.any?(@negations, &Map.has_key?(comparison, &1))

    negation =
      cond do
        not negated? or cardinalities == [] -> []
        :many in cardinalities -> ["negated inside a to-many relationship"]
        true -> ["negated inside to-one relationships"]
      end

    date_bound =
      if type == "TimestamptzComparisonExp" and
           comparison |> Map.values() |> Enum.any?(&date_only?/1),
         do: ["date-only bound on a timestamp"],
         else: []

    negation ++ date_bound
  end

  defp comparison_facts(_comparison, _type, _cardinalities), do: []

  defp date_only?(value) when is_binary(value), do: Regex.match?(~r/\A\d{4}-\d{2}-\d{2}\z/, value)
  defp date_only?(_value), do: false

  defp named(nil), do: nil
  defp named(%{"ofType" => nil, "name" => name}), do: name
  defp named(%{"ofType" => inner}), do: named(inner)

  defp list?(%{"kind" => "LIST"}), do: true
  defp list?(%{"ofType" => inner}), do: list?(inner)
  defp list?(_type), do: false
end
