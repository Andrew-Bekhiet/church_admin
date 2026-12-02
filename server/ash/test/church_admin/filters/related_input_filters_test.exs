defmodule ChurchAdmin.Filters.RelatedInputFiltersTest do
  use ExUnit.Case, async: true

  alias ChurchAdmin.Filters.RelatedInputFilters

  defp filterable_through_relationships do
    for domain <- Application.fetch_env!(:church_admin, :ash_domains),
        resource <- Ash.Domain.Info.resources(domain),
        AshGraphql.Resource in Spark.extensions(resource),
        AshGraphql.Resource.Info.type(resource) != nil,
        Ash.Resource.Info.public_relationships(resource) != [],
        do: resource
  end

  defp prepared_by_related_input_filters?(resource) do
    resource
    |> Ash.Resource.Info.preparations()
    |> Enum.any?(&match?(%{preparation: {RelatedInputFilters, _}}, &1))
  end

  test "every resource a client can filter through a relationship reads it as Hasura did" do
    missing =
      Enum.reject(filterable_through_relationships(), &prepared_by_related_input_filters?/1)

    assert missing == [],
           "add ChurchAdmin.Filters.RelatedInputFiltersFragment to the fragments of " <>
             inspect(missing)
  end
end
