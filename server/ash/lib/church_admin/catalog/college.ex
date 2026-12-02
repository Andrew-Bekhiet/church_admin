defmodule ChurchAdmin.Catalog.College do
  use Ash.Resource,
    domain: ChurchAdmin.Catalog,
    data_layer: AshPostgres.DataLayer,
    extensions: [AshGraphql.Resource],
    fragments: [
      ChurchAdmin.Filters.RelatedInputFiltersFragment,
      ChurchAdmin.Authz.Fragments.Lookup
    ]

  alias ChurchAdmin.Authz.Checks.System
  alias ChurchAdmin.Catalog.University
  alias ChurchAdmin.Types.Text

  graphql do
    type :college
    keyset_field :keyset

    relationships [:university]

    queries do
      get :college, :read
      list :colleges, :read
    end

    mutations do
      create :create_college, :create_college
    end
  end

  postgres do
    table "colleges"
    repo ChurchAdmin.Repo
    migration_defaults id: ~S[fragment("gen_random_uuid()")]
    identity_index_names unique_name: "colleges_name_key"

    references do
      reference :university, on_delete: :restrict, on_update: :restrict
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

    create :create_college do
      accept [:name, :university_id]
      upsert? true
      upsert_identity :unique_name
      upsert_fields [:name]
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
    attribute :university_id, :uuid, public?: true
  end

  relationships do
    belongs_to :university, University, define_attribute?: false, public?: true
  end

  identities do
    identity :unique_name, [:name]
  end
end
