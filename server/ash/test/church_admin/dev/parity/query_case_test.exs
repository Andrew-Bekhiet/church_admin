defmodule ChurchAdmin.Dev.Parity.QueryCaseTest do
  use ExUnit.Case, async: true

  alias ChurchAdmin.Dev.Parity.{Difference, QueryCase}

  describe "components/1" do
    test "a combination names the two cases it combines" do
      assert QueryCase.components(
               "combination or-of-not: Person (Person tags.tag MultiSelectOperator.isEmpty) ? " <>
                 "(Person address.street PrimitiveOperator.isNull)"
             ) == [
               "Person tags.tag MultiSelectOperator.isEmpty",
               "Person address.street PrimitiveOperator.isNull"
             ]
    end

    test "a plain case has no components" do
      assert QueryCase.components("Person tags.tag MultiSelectOperator.isEmpty") == []
    end
  end

  describe "compared_components/1" do
    @combination "combination and: Person (Person a MultiSelectOperator.isEmpty) ? (Person b PrimitiveOperator.isNull)"

    test "a combination whose results differ names its components" do
      for kind <- ~w(rows_differ order_differs) do
        assert QueryCase.compared_components(%Difference{
                 rule: "query",
                 subject: @combination,
                 kind: kind
               }) == ["Person a MultiSelectOperator.isEmpty", "Person b PrimitiveOperator.isNull"]
      end
    end

    test "a combination that failed on one side is not explained by its components" do
      assert QueryCase.compared_components(%Difference{
               rule: "query",
               subject: @combination,
               kind: "failed_on_ash"
             }) == []
    end
  end

  describe "not_empty_twin/1" do
    test "an isEmpty case's twin is the isNotEmpty case on the same field" do
      assert QueryCase.not_empty_twin("Person tags.tag MultiSelectOperator.isEmpty") ==
               {:ok, "Person tags.tag MultiSelectOperator.isNotEmpty"}

      assert QueryCase.not_empty_twin("Person tags.tag MultiSelectOperator.isEmpty #2") ==
               {:ok, "Person tags.tag MultiSelectOperator.isNotEmpty #2"}
    end

    test "other cases have no twin" do
      assert QueryCase.not_empty_twin("Person tags.tag MultiSelectOperator.isNotEmpty") == :error
      assert QueryCase.not_empty_twin("Person name StringOperator.isEmpty") == :error
    end
  end

  describe "partition?/3" do
    test "empty and non-empty results partition the list when disjoint and complete" do
      assert QueryCase.partition?(["a"], ["b", "c"], ["a", "b", "c"])
    end

    test "an overlap or a row in neither set is no partition" do
      refute QueryCase.partition?(["a", "b"], ["b", "c"], ["a", "b", "c"])
      refute QueryCase.partition?(["a"], ["b"], ["a", "b", "c"])
    end
  end
end
