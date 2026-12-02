defmodule ChurchAdminWeb.Graphql.DestroyMutationsTest do
  use ExUnit.Case, async: true

  alias ChurchAdminWeb.Graphql.LoadDestroyedRecordSelection

  @loads_selection {LoadDestroyedRecordSelection, :load_selection, []}

  defp destroy_mutations do
    for domain <- Application.fetch_env!(:church_admin, :ash_domains),
        resource <- Ash.Domain.Info.resources(domain),
        AshGraphql.Resource in Spark.extensions(resource),
        mutation <- AshGraphql.Resource.Info.mutations(resource, domain),
        mutation.type == :destroy,
        do: {resource, mutation}
  end

  test "there are destroy mutations to check" do
    assert destroy_mutations() != []
  end

  test "every destroy mutation loads what the client selected on the destroyed record" do
    missing =
      for {resource, mutation} <- destroy_mutations(),
          mutation.modify_resolution != @loads_selection,
          do: {resource, mutation.name}

    assert missing == [],
           "add `modify_resolution: #{inspect(@loads_selection)}` to " <> inspect(missing)
  end
end
