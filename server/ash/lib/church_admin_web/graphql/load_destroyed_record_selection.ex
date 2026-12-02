defmodule ChurchAdminWeb.Graphql.LoadDestroyedRecordSelection do
  @moduledoc """
  The `modify_resolution` of every destroy mutation: loads the calculations,
  aggregates and relationships the client selected on the destroyed record.

  AshGraphql (1.12, and 1.13 alike) puts them on the mutation's query and
  passes no `load:` to `Ash.bulk_destroy`, and Ash's atomic strategies (soft
  destroys run as updates) load only `load:`, so they reached serialization
  unloaded after the write had committed. `lazy?` keeps what a non-atomic destroy already
  loaded before the write. `ChurchAdminWeb.Graphql.DestroyMutationsTest`
  fails for a destroy mutation without it.
  """

  alias AshGraphql.Graphql.Resolver

  @spec load_selection(Absinthe.Resolution.t(), Ash.Query.t(), term()) ::
          Absinthe.Resolution.t()
  def load_selection(
        %Absinthe.Resolution{value: %{result: %{__struct__: resource} = record} = value} =
          resolution,
        %Ash.Query{} = query,
        {:ok, _destroyed}
      ) do
    domain = Ash.Resource.Info.domain(resource)

    case Ash.load(record, query,
           lazy?: true,
           reuse_values?: true,
           domain: domain,
           actor: resolution.context[:actor],
           tenant: resolution.context[:tenant],
           authorize?: AshGraphql.Domain.Info.authorize?(domain)
         ) do
      {:ok, loaded} ->
        %{resolution | value: %{value | result: loaded}}

      {:error, error} ->
        Absinthe.Resolution.put_result(
          resolution,
          Resolver.to_resolution({:error, error}, resolution.context, domain)
        )
    end
  end

  def load_selection(resolution, _query, _result), do: resolution
end
