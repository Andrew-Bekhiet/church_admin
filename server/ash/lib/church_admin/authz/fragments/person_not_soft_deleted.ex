defmodule ChurchAdmin.Authz.Fragments.PersonNotSoftDeleted do
  @moduledoc """
  For the latest-per-person views (`latest_calls`, `latest_confessions`,
  `latest_kodases`): a row is read only while its person is not soft-deleted.
  Master served these views only through `persons`, whose permission hides
  soft-deleted persons, while the history rows behind them stay readable on
  their own roots. Added next to `ChurchAdmin.Authz.Fragments.PersonChild`.
  """

  use Spark.Dsl.Fragment, of: Ash.Resource, authorizers: [Ash.Policy.Authorizer]

  policies do
    policy action_type(:read) do
      authorize_if expr(exists(person, is_nil(deleted_at)))
    end
  end
end
