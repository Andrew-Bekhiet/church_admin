defmodule ChurchAdmin.Activity.Edit do
  use Ash.Resource,
    domain: ChurchAdmin.Activity,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [AshGraphql.Resource],
    fragments: [
      ChurchAdmin.Filters.RelatedInputFiltersFragment,
      ChurchAdmin.Authz.Fragments.HistoryRecord
    ]

  alias ChurchAdmin.Accounts.User
  alias ChurchAdmin.Authz.Checks.{InScope, System}
  alias ChurchAdmin.Types.Text

  graphql do
    type :edit
    keyset_field :keyset

    relationships [:user]

    queries do
      list :edits, :read
    end
  end

  postgres do
    schema "history"
    table "edit_history"
    repo ChurchAdmin.Repo
    migration_types table: :name

    migration_defaults time: ~S[fragment("now()")],
                       audit_id: ~S[fragment("gen_random_uuid()")]

    references do
      reference :user,
        on_delete: :restrict,
        on_update: :restrict,
        name: "edit_history_user_uid_fkey"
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

    create :record do
      public? false
      accept [:table, :record_id, :recorded_by, :user_role]
      change atomic_set(:time, expr(fragment("now()")))
    end
  end

  policies do
    bypass System do
      authorize_if always()
    end

    policy action_type(:read) do
      authorize_if {InScope, entity: :history_record, access: :read}
    end
  end

  attributes do
    attribute :table, Text, allow_nil?: false, public?: true
    attribute :record_id, :uuid, allow_nil?: false, public?: true

    attribute :time, AshPostgres.TimestamptzUsec,
      allow_nil?: false,
      default: &DateTime.utc_now/0,
      public?: true

    attribute :recorded_by, :uuid, generated?: true, public?: true
    attribute :user_role, Text, allow_nil?: false, generated?: true

    attribute :audit_id, :uuid,
      primary_key?: true,
      allow_nil?: false,
      default: &Ash.UUIDv7.generate/0
  end

  relationships do
    belongs_to :user, User,
      source_attribute: :recorded_by,
      destination_attribute: :uid,
      define_attribute?: false,
      public?: true
  end
end
