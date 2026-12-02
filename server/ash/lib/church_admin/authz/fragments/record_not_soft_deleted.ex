defmodule ChurchAdmin.Authz.Fragments.RecordNotSoftDeleted do
  @moduledoc """
  For the latest-per-record views (`latest_visits`, `latest_father_visits`,
  `latest_edits`): a row is read only while the record it points at (its
  `table` and `record_id`) is not soft-deleted. Master served these views
  only through the records, whose permissions hide soft-deleted rows, while
  the visit and edit rows behind them stay readable on their own roots. The
  resource needs the relationships of
  `ChurchAdmin.Authz.Fragments.HistoryRecord`. A row of a table without soft
  deletes stays readable, and so does a left join that found no row, since
  every `exists` is false for it.
  """

  use Spark.Dsl.Fragment, of: Ash.Resource, authorizers: [Ash.Policy.Authorizer]

  policies do
    policy action_type(:read) do
      forbid_if expr(
                  (table == "persons" and exists(record_person, not is_nil(deleted_at))) or
                    (table == "families" and exists(record_family, not is_nil(deleted_at))) or
                    (table == "services" and exists(record_service, not is_nil(deleted_at))) or
                    (table == "classes" and exists(record_class, not is_nil(deleted_at))) or
                    (table == "groups" and exists(record_group, not is_nil(deleted_at))) or
                    (table == "areas" and exists(record_area, not is_nil(deleted_at))) or
                    (table == "streets" and exists(record_street, not is_nil(deleted_at))) or
                    (table == "stores" and exists(record_store, not is_nil(deleted_at)))
                )

      authorize_if always()
    end
  end
end
