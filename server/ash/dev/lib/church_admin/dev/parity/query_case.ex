defmodule ChurchAdmin.Dev.Parity.QueryCase do
  @moduledoc """
  What rule 3 reads from a query case's description
  (`<Type> <field path> <Operator.name>[ #n]`, or
  `combination <logic>: <Type> (<case>) ? (<case>)`), which branch case a
  master case is paired with, which cases a `--case` selection picks, and the
  partition check behind class A: master's multi-select "is empty" sends the
  same filter as "is not empty", so the branch's own "is empty" can only be
  checked against its own "is not empty".
  """

  alias ChurchAdmin.Dev.Parity.Difference

  # Master's client walks a many-to-many through its join rows
  # (`adminUsers.user`); the branch's offers the related rows themselves
  # (decisions 50 and 62). A null check on the join row's target is master's
  # spelling of an empty check on the list.
  @flattened_join_rows ~w(adminUsers.user areas.area children.child hobbies.hobby parents.parent streets.street tags.tag)

  @doc """
  The description of the branch case paired with a master case: the same
  description, or for a case through a many-to-many's join rows, the branch's
  case on the list itself when the branch offers it.
  """
  @spec paired_branch_description(String.t(), %{String.t() => term()}) :: String.t()
  def paired_branch_description(description, branch_cases) do
    with false <- Map.has_key?(branch_cases, description),
         [type, path, operator] <- String.split(description, " ", parts: 3),
         true <- path in @flattened_join_rows,
         [relationship, _target] = String.split(path, "."),
         paired = "#{type} #{relationship} #{list_operator(operator)}",
         true <- Map.has_key?(branch_cases, paired) do
      paired
    else
      _unpaired -> description
    end
  end

  defp list_operator("PrimitiveOperator.isNull"), do: "MultiSelectOperator.isEmpty"
  defp list_operator("PrimitiveOperator.isNotNull"), do: "MultiSelectOperator.isNotEmpty"
  defp list_operator(operator), do: operator

  @spec selected?([String.t()], String.t()) :: boolean()
  def selected?(requested, description),
    do: requested == [] or Enum.any?(requested, &String.contains?(description, &1))

  @doc """
  Whether a `--case` selection picks a master case: through its own
  description or the description of the branch case paired with it.
  """
  @spec master_selected?([String.t()], String.t(), %{String.t() => term()}) :: boolean()
  def master_selected?(requested, description, branch_cases) do
    selected?(requested, description) or
      selected?(requested, paired_branch_description(description, branch_cases))
  end

  @doc """
  Whether a `--case` selection picks a branch case: through its own
  description or the description of a master case paired with it.
  """
  @spec branch_selected?([String.t()], String.t(), [String.t()], %{String.t() => term()}) ::
          boolean()
  def branch_selected?(requested, description, master_descriptions, branch_cases) do
    selected?(requested, description) or
      Enum.any?(master_descriptions, fn master_description ->
        selected?(requested, master_description) and
          paired_branch_description(master_description, branch_cases) == description
      end)
  end

  @spec components(String.t()) :: [String.t()]
  def components(description) do
    case Regex.run(~r/\Acombination [^:]+: \S+ \((.+)\) \? \((.+)\)\z/, description,
           capture: :all_but_first
         ) do
      [first, second] -> [first, second]
      nil -> []
    end
  end

  @doc """
  The components a differing combination may be explained by: only a result
  difference inherits; a combination that failed on a side has a cause of its
  own.
  """
  @spec compared_components(Difference.t()) :: [String.t()]
  def compared_components(%Difference{kind: kind, subject: subject})
      when kind in ["rows_differ", "order_differs"],
      do: components(subject)

  def compared_components(%Difference{}), do: []

  @spec not_empty_twin(String.t()) :: {:ok, String.t()} | :error
  def not_empty_twin(description) do
    case Regex.run(~r/\A(.+ )MultiSelectOperator\.isEmpty((?: #\d+)?)\z/, description,
           capture: :all_but_first
         ) do
      [prefix, variant] -> {:ok, "#{prefix}MultiSelectOperator.isNotEmpty#{variant}"}
      nil -> :error
    end
  end

  @doc """
  The class A fact from the pages of the branch's own is-empty, is-not-empty
  and unfiltered results; a query that failed leaves the partition unchecked.
  """
  @spec partition_fact([{:ok, [[String.t()]]} | {:error, :ash, String.t()}]) :: String.t()
  def partition_fact([{:ok, empty}, {:ok, non_empty}, {:ok, all}]) do
    if partition?(List.flatten(empty), List.flatten(non_empty), List.flatten(all)),
      do: "master sends isNotEmpty for isEmpty, branch partitions",
      else: "master sends isNotEmpty for isEmpty, branch does not partition"
  end

  def partition_fact(_results_with_a_failure),
    do: "master sends isNotEmpty for isEmpty, branch partition check failed"

  @spec partition?([String.t()], [String.t()], [String.t()]) :: boolean()
  def partition?(empty_ids, non_empty_ids, all_ids) do
    empty = MapSet.new(empty_ids)
    non_empty = MapSet.new(non_empty_ids)

    MapSet.disjoint?(empty, non_empty) and
      empty |> MapSet.union(non_empty) |> MapSet.equal?(MapSet.new(all_ids))
  end
end
