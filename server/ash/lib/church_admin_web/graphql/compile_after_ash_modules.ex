defmodule ChurchAdminWeb.Graphql.CompileAfterAshModules do
  @moduledoc """
  `use ChurchAdminWeb.Graphql.CompileAfterAshModules, domains: [...]` makes the
  using module depend at compile time on every domain and every resource of
  those domains, so it recompiles whenever one of them does.

  AshGraphql builds the schema at compile time from the domains it is given,
  but `Application.compile_env!/2` hands it their names as data, so Elixir
  records no dependency and a changed resource left the compiled schema stale
  until `mix compile --force`. A `require` alone is only an export dependency,
  so each module is called by name in the module body instead.
  """

  defmacro __using__(opts) do
    domains = opts |> Keyword.fetch!(:domains) |> Code.eval_quoted([], __CALLER__) |> elem(0)

    for domain <- domains, module <- [domain | Ash.Domain.Info.resources(domain)] do
      quote do: _ = unquote(module).__info__(:module)
    end
  end
end
