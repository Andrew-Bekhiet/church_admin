defmodule ChurchAdmin.Dev.Parity.OutcomeKindTest do
  use ExUnit.Case, async: true

  alias ChurchAdmin.Dev.Parity.OutcomeKind

  test "the same decision on both twins is no difference" do
    for {hasura, ash} <- [
          {:accepted, :accepted},
          {:rejected, :rejected},
          {:rejected, :forbidden}
        ] do
      assert OutcomeKind.of(hasura, ash) == nil, inspect({hasura, ash})
    end
  end

  test "Hasura ignoring a write Ash rejects is its own kind" do
    assert OutcomeKind.of(:ignored, :rejected) == "hasura_ignores_ash_rejects"
    assert OutcomeKind.of(:ignored, :forbidden) == "hasura_ignores_ash_rejects"
  end

  test "an Ash crash is never an ordinary outcome difference" do
    for hasura <- [:accepted, :rejected, :ignored] do
      assert OutcomeKind.of(hasura, :crashed) == "ash_crashed", inspect(hasura)
    end
  end

  test "any other pair is an outcome difference" do
    assert OutcomeKind.of(:accepted, :forbidden) == "outcome_differs"
    assert OutcomeKind.of(:accepted, :rejected) == "outcome_differs"
    assert OutcomeKind.of(:rejected, :accepted) == "outcome_differs"
  end
end
