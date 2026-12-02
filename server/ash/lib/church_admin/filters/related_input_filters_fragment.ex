defmodule ChurchAdmin.Filters.RelatedInputFiltersFragment do
  @moduledoc """
  Adds `ChurchAdmin.Filters.RelatedInputFilters` to every read of a resource.
  `ChurchAdmin.Filters.RelatedInputFiltersTest` fails for a resource with a
  GraphQL type and a public relationship that does not list this fragment.
  """

  use Spark.Dsl.Fragment, of: Ash.Resource

  preparations do
    prepare ChurchAdmin.Filters.RelatedInputFilters
  end
end
