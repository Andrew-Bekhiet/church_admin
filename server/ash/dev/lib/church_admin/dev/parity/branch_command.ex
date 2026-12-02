defmodule ChurchAdmin.Dev.Parity.BranchCommand do
  @moduledoc """
  Runs one of this checkout's client mutation documents as `actor` through
  the phases `/gql` runs (`ChurchAdminWeb.Graphql.Pipeline`), so AshGraphql
  finds the target with the actor's read policies and answers `not_found` for
  a row the actor cannot see, as the API does. Only the token plugs are left
  out: the caller builds the actor they would.

  The outcome is read from the first error's code: `forbidden` and
  `forbidden_field` are `:forbidden`, an error AshGraphql could not classify
  (`something_went_wrong`) is `:crashed`, as is a raise while the document
  runs (the API answers 500 to it), a document the schema refused
  (`invalid_document`, no `data`) is `:harness_error`, and every other code is
  `:rejected`.

  `run_document` stands in for `Pipeline.run_parsed/4` only in tests that
  need a raise the real schema no longer has.
  """

  alias Absinthe.Language
  alias Absinthe.Language.Source
  alias Absinthe.Phase.Parse
  alias ChurchAdmin.Authz.Actor
  alias ChurchAdminWeb.Graphql.Pipeline

  @type outcome :: {:accepted | :forbidden | :rejected | :crashed | :harness_error, String.t()}

  @forbidden_codes ~w(forbidden forbidden_field)

  @type run_document :: (Language.Document.t(), String.t(), map(), Actor.t() -> map())

  @spec run(String.t(), String.t(), map(), Actor.t(), run_document()) :: outcome()
  def run(
        document,
        operation,
        variables,
        %Actor{} = actor,
        run_document \\ &Pipeline.run_parsed/4
      ) do
    case Parse.run(%Source{body: document}, []) do
      {:ok, %{input: parsed}} ->
        run_parsed(run_document, parsed, operation, variables, actor)

      {:error, blueprint} ->
        {:harness_error, "unparsable document #{operation}: #{inspect(blueprint.execution)}"}
    end
  end

  defp run_parsed(run_document, parsed, operation, variables, actor) do
    parsed |> run_document.(operation, variables, actor) |> outcome()
  rescue
    error -> {:crashed, "raised " <> Exception.message(error)}
  end

  defp outcome(%{data: _data, errors: [_ | _] = errors}), do: {decision(errors), detail(errors)}
  defp outcome(%{data: _data}), do: {:accepted, ""}
  defp outcome(%{errors: errors}), do: {:harness_error, detail(errors)}

  defp decision([first | _]) do
    case code(first) do
      code when code in @forbidden_codes -> :forbidden
      "something_went_wrong" -> :crashed
      "invalid_document" -> :harness_error
      _rejected -> :rejected
    end
  end

  defp detail(errors),
    do: errors |> Enum.map(&"#{code(&1)}: #{&1.message}") |> Enum.uniq() |> Enum.join("; ")

  defp code(error), do: get_in(error, [:extensions, :code])
end
