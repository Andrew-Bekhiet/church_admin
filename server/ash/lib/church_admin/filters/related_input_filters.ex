defmodule ChurchAdmin.Filters.RelatedInputFilters do
  @moduledoc """
  Gives a client's filter through a relationship the meaning master's Hasura
  gave it, where a related row the actor cannot read does not exist.

  Through a to-many relationship that is `exists`. AshSql would left-join the
  related rows and test each one, so `not(phones.phone == x)` kept a person
  with another phone, and `is_nil(grants.area)` kept a user with no grant at
  all.

  Each comparison in the filter input whose reference crosses a to-many
  relationship becomes `exists(<path up to that relationship>, <comparison on
  the rest>)`, so `not` over it is "no related row matches". The client sends
  one comparison per relationship path, so comparisons are not grouped: two
  conditions on the same to-many relationship may hold on different rows, as
  two Hasura filters did. Only references that came from filter input are
  rewritten; the `exists` is input too, so Ash authorizes every relationship
  on its path inside it.

  Through to-one relationships only, a comparison that no null satisfies
  (`==`, `!=`, `in`, `<`, `>`, `contains`, `ilike`, ... between the reference
  and plain values) becomes `exists(<path>, <comparison on the rest>)`, as
  Hasura emitted it: the planner joins it and can use the indexes a `CASE`
  hid, and `not` over it keeps a parent whose related row is missing or
  unreadable. Comparisons joined by `and`/`or` on one to-one path share one
  `exists`, since there is only one related row.

  Every other comparison through to-one relationships (`is_nil`, or
  references through more than one path) reads a reference as nil unless the
  actor can read every related row on its path: `if(exists(<path>, true),
  <ref>, nil)`, the shape Ash gives an authorized calculation. A missing row
  already read as nil through the left join; a row the actor cannot read (a
  soft-deleted street, a family out of scope) now reads the same. Ash would
  otherwise add the related read policy to the `WHERE` of the whole query,
  which dropped the parent, so "the address has no street" missed persons on
  a deleted street and "the last call has no recorder" missed persons without
  calls. The reference stops being input, so the `exists`, which is input, is
  what authorizes the path.

  Every resource with a GraphQL type takes this through
  `ChurchAdmin.Filters.RelatedInputFiltersFragment`.
  """

  use Ash.Resource.Preparation

  alias Ash.Query.{BooleanExpression, Exists, Not, Ref}
  alias Ash.Query.Function.{Contains, StringEndsWith, StringStartsWith}
  alias Ash.Query.Operator.{Eq, GreaterThan, GreaterThanOrEqual, In, LessThan}
  alias Ash.Query.Operator.{LessThanOrEqual, NotEq}
  alias AshPostgres.Functions.{ILike, Like}

  @comparisons_no_null_satisfies [
    Eq,
    NotEq,
    In,
    LessThan,
    LessThanOrEqual,
    GreaterThan,
    GreaterThanOrEqual,
    Contains,
    StringStartsWith,
    StringEndsWith,
    ILike,
    Like
  ]

  @impl Ash.Resource.Preparation
  def prepare(%Ash.Query{filter: %Ash.Filter{expression: expression} = filter} = query, _, _) do
    %{query | filter: %{filter | expression: rewrite(query.resource, expression)}}
  end

  def prepare(query, _opts, _context), do: query

  defp rewrite(resource, %BooleanExpression{left: left, right: right} = expression) do
    %{expression | left: rewrite(resource, left), right: rewrite(resource, right)}
    |> share_to_one_exists(resource)
  end

  defp rewrite(resource, %Not{expression: expression} = negation),
    do: %{negation | expression: rewrite(resource, expression)}

  defp rewrite(_resource, %Exists{} = exists), do: exists

  defp rewrite(resource, comparison) do
    case to_many_crossing(resource, comparison) do
      nil -> rewrite_through_to_one(resource, comparison)
      path -> exists_over(resource, path, comparison)
    end
  end

  defp rewrite_through_to_one(resource, comparison) do
    case input_relationship_paths(comparison) do
      [] ->
        comparison

      [path] ->
        if no_null_satisfies?(comparison),
          do: exists_over(resource, path, comparison),
          else: nil_unless_related_rows_readable(comparison)

      _paths ->
        nil_unless_related_rows_readable(comparison)
    end
  end

  defp input_relationship_paths(comparison) do
    comparison
    |> Ash.Filter.list_refs()
    |> Enum.flat_map(fn
      %Ref{input?: true, relationship_path: [_ | _] = path} -> [path]
      _ref -> []
    end)
    |> Enum.uniq()
  end

  defp no_null_satisfies?(%comparison{} = expression)
       when comparison in @comparisons_no_null_satisfies,
       do: expression |> operands() |> Enum.all?(&(match?(%Ref{}, &1) or not Ash.Expr.expr?(&1)))

  defp no_null_satisfies?(_expression), do: false

  defp operands(%{arguments: arguments}), do: arguments
  defp operands(%{left: left, right: right}), do: [left, right]

  defp share_to_one_exists(
         %BooleanExpression{
           op: op,
           left: %Exists{path: path, expr: left, input?: true},
           right: %Exists{path: path, expr: right, input?: true}
         } = expression,
         resource
       ) do
    if to_one_path?(resource, path),
      do: %{Exists.new(path, BooleanExpression.new(op, left, right)) | input?: true},
      else: expression
  end

  defp share_to_one_exists(expression, _resource), do: expression

  defp to_one_path?(resource, path), do: path_to_first_to_many(resource, path) == nil

  defp nil_unless_related_rows_readable(comparison) do
    Ash.Filter.map(comparison, fn
      %Ref{input?: true, relationship_path: [_ | _] = path} = ref ->
        readable = %{Exists.new(path, true) | input?: true}
        {:ok, guarded} = Ash.Query.Function.If.new([readable, %{ref | input?: false}, nil])
        {:halt, guarded}

      other ->
        other
    end)
  end

  defp to_many_crossing(resource, comparison) do
    comparison
    |> Ash.Filter.list_refs()
    |> Enum.find_value(fn
      %Ref{input?: true, relationship_path: [_ | _] = path} ->
        path_to_first_to_many(resource, path)

      _ref ->
        nil
    end)
  end

  defp path_to_first_to_many(resource, path), do: path_to_first_to_many(resource, path, [])

  defp path_to_first_to_many(_resource, [], _walked), do: nil

  defp path_to_first_to_many(resource, [name | rest], walked) do
    case Ash.Resource.Info.relationship(resource, name) do
      %{cardinality: :many} -> Enum.reverse([name | walked])
      relationship -> path_to_first_to_many(relationship.destination, rest, [name | walked])
    end
  end

  defp exists_over(resource, path, comparison) do
    depth = length(path)

    body =
      Ash.Filter.map(comparison, fn
        %Ref{input?: true, relationship_path: ref_path} = ref ->
          if Enum.take(ref_path, depth) == path,
            do: {:halt, %{ref | relationship_path: Enum.drop(ref_path, depth)}},
            else: ref

        other ->
          other
      end)

    destination = Ash.Resource.Info.related(resource, path)
    %{Exists.new(path, rewrite(destination, body)) | input?: true}
  end
end
