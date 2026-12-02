defmodule ChurchAdmin.Dev.Parity.QueryCaseTest do
  use ExUnit.Case, async: true

  alias ChurchAdmin.Dev.Parity.QueryCase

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
