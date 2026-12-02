defmodule ChurchAdmin.Dev.Parity.QueryCase do
  @moduledoc """
  What rule 3 reads from a query case's description
  (`<Type> <field path> <Operator.name>[ #n]`, or
  `combination <logic>: <Type> (<case>) ? (<case>)`), and the partition check
  behind class A: master's multi-select "is empty" sends the same filter as
  "is not empty", so the branch's own "is empty" can only be checked against
  its own "is not empty".
  """

  @spec components(String.t()) :: [String.t()]
  def components(description) do
    case Regex.run(~r/\Acombination [^:]+: \S+ \((.+)\) \? \((.+)\)\z/, description,
           capture: :all_but_first
         ) do
      [first, second] -> [first, second]
      nil -> []
    end
  end

  @spec not_empty_twin(String.t()) :: {:ok, String.t()} | :error
  def not_empty_twin(description) do
    case Regex.run(~r/\A(.+ )MultiSelectOperator\.isEmpty((?: #\d+)?)\z/, description,
           capture: :all_but_first
         ) do
      [prefix, variant] -> {:ok, "#{prefix}MultiSelectOperator.isNotEmpty#{variant}"}
      nil -> :error
    end
  end

  @spec partition?([String.t()], [String.t()], [String.t()]) :: boolean()
  def partition?(empty_ids, non_empty_ids, all_ids) do
    empty = MapSet.new(empty_ids)
    non_empty = MapSet.new(non_empty_ids)

    MapSet.disjoint?(empty, non_empty) and
      empty |> MapSet.union(non_empty) |> MapSet.equal?(MapSet.new(all_ids))
  end
end
