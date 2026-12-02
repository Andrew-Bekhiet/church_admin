defmodule ChurchAdmin.Dev.Parity.OutcomeKind do
  @moduledoc """
  The rule 4 difference kind for a probe's two outcomes, or nil when both
  twins decided alike (Ash's `forbidden` counts as a rejection). Hasura's
  null answer without writes (`ignored`) against an Ash rejection is
  `hasura_ignores_ash_rejects`. An Ash crash is `ash_crashed`, never `outcome_differs`, so an
  expected entry written for a rejection cannot explain it.
  """

  @spec of(:accepted | :rejected | :ignored, :accepted | :rejected | :forbidden | :crashed) ::
          String.t() | nil
  def of(_hasura, :crashed), do: "ash_crashed"

  def of(hasura, ash) do
    case {hasura, decision(ash)} do
      {same, same} -> nil
      {:ignored, :rejected} -> "hasura_ignores_ash_rejects"
      _different -> "outcome_differs"
    end
  end

  defp decision(:forbidden), do: :rejected
  defp decision(outcome), do: outcome
end
