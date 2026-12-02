defmodule ChurchAdmin.Catalog.Father do
  use Ash.Resource,
    domain: ChurchAdmin.Catalog,
    data_layer: AshPostgres.DataLayer,
    extensions: [AshGraphql.Resource],
    fragments: [
      ChurchAdmin.Filters.RelatedInputFiltersFragment,
      ChurchAdmin.Authz.Fragments.Lookup
    ]

  alias ChurchAdmin.Authz.Checks.System
  alias ChurchAdmin.Catalog.Church
  alias ChurchAdmin.Types.Text

  graphql do
    type :father
    keyset_field :keyset

    relationships [:church]

    queries do
      get :father, :read
      list :fathers, :read
    end

    mutations do
      create :create_father, :create_father
    end
  end

  postgres do
    table "fathers"
    repo ChurchAdmin.Repo
    migration_defaults id: ~S[fragment("gen_random_uuid()")]
    identity_index_names unique_name: "fathers_name_key"

    references do
      reference :church, on_delete: :restrict, on_update: :restrict
    end
  end

  actions do
    read :read do
      primary? true

      pagination keyset?: true,
                 countable: true,
                 required?: false,
                 default_limit: 25,
                 max_page_size: 1000
    end

    create :create_father do
      accept [:name, :church_id]
      upsert? true
      upsert_identity :unique_name
      upsert_fields [:name]
      change set_attribute(:is_hidden, true)
    end
  end

  policies do
    bypass System do
      authorize_if always()
    end
  end

  attributes do
    attribute :id, :uuid,
      primary_key?: true,
      allow_nil?: false,
      default: &Ash.UUIDv7.generate/0,
      public?: true

    attribute :name, Text, allow_nil?: false, public?: true
    attribute :church_id, :uuid, public?: true
    attribute :is_hidden, :boolean, allow_nil?: false, default: true, public?: true
  end

  relationships do
    belongs_to :church, Church, define_attribute?: false, public?: true
  end

  identities do
    identity :unique_name, [:name]
  end
end
