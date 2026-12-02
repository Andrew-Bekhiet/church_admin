defmodule ChurchAdmin.Operations.FingerprintSyncStatus do
  @moduledoc """
  The single row holding when the fingerprint sync last reached the server,
  so every approved user sees whether the BioTime poller is alive.
  """

  use Ash.Resource,
    domain: ChurchAdmin.Operations,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [AshGraphql.Resource]

  alias ChurchAdmin.Authz.Checks.{Approved, System}

  graphql do
    type :fingerprint_sync_status
    keyset_field :keyset

    queries do
      list :fingerprint_sync_statuses, :read
    end
  end

  postgres do
    schema "operations"
    table "fingerprint_sync_status"
    repo ChurchAdmin.Repo
    migration_defaults is_the_single_row: "true"

    check_constraints do
      check_constraint :is_the_single_row, "fingerprint_sync_status_holds_a_single_row_check",
        check: "is_the_single_row"
    end
  end

  actions do
    read :read do
      primary? true

      pagination keyset?: true,
                 countable: true,
                 required?: false,
                 default_limit: 100,
                 max_page_size: 1000
    end

    create :mark_synced_unless_a_later_sync_is_recorded do
      accept [:last_synced_at]
      upsert? true
      upsert_fields [:last_synced_at]
      upsert_condition expr(last_synced_at < upsert_conflict(:last_synced_at))
      return_skipped_upsert? true
    end
  end

  policies do
    bypass System do
      authorize_if always()
    end

    policy action_type(:read) do
      authorize_if Approved
    end
  end

  attributes do
    attribute :is_the_single_row, :boolean,
      primary_key?: true,
      allow_nil?: false,
      default: true,
      writable?: false

    attribute :last_synced_at, AshPostgres.TimestamptzUsec, allow_nil?: false, public?: true
  end
end
