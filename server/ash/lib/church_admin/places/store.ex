defmodule ChurchAdmin.Places.Store do
  use Ash.Resource,
    domain: ChurchAdmin.Places,
    data_layer: AshPostgres.DataLayer,
    extensions: [AshGraphql.Resource, AshArchival.Resource],
    fragments: [
      ChurchAdmin.Filters.RelatedInputFiltersFragment,
      ChurchAdmin.Authz.Fragments.ScopedEntity,
      ChurchAdmin.Archival.HideArchived,
      ChurchAdmin.Files.RecordsPhoto
    ]

  alias ChurchAdmin.Accounts.User
  alias ChurchAdmin.Activity.{Edit, LatestEdit, LatestVisit, Visit}
  alias ChurchAdmin.Authz.Calculations.UserCanEdit
  alias ChurchAdmin.Authz.Changes.RecheckAfterUpdate
  alias ChurchAdmin.Authz.Checks.{ApprovedWithPermission, InScope, RelatedInScope, System}
  alias ChurchAdmin.Changes.StampActor
  alias ChurchAdmin.Errors.Codes
  alias ChurchAdmin.History.Changes.RecordEdit
  alias ChurchAdmin.People.Family
  alias ChurchAdmin.Places.Address
  alias ChurchAdmin.Places.Calculations.IntersectsGeography
  alias ChurchAdmin.Places.Changes.ApplyOwnerAddress
  alias ChurchAdmin.Places.Invariants
  alias ChurchAdmin.Places.Types.AddressInput
  alias ChurchAdmin.Types.{Geography, Text}
  alias ChurchAdmin.Validations.{InvariantHolds, ReferencesVisible}

  graphql do
    type :store
    keyset_field :keyset

    relationships [:address, :admin_family, :latest_edit, :edits, :latest_visit, :visits]

    queries do
      get :store, :read
      list :stores, :read
    end

    mutations do
      create :create_store, :create_store
      update :update_store, :update_store

      destroy :delete_store, :destroy,
        modify_resolution:
          {ChurchAdminWeb.Graphql.LoadDestroyedRecordSelection, :load_selection, []}
    end
  end

  postgres do
    table "stores"
    repo ChurchAdmin.Repo
    migration_defaults id: ~S[fragment("gen_random_uuid()")]
    migration_types color: :bigint

    references do
      reference :admin_family, on_delete: :nilify, on_update: :restrict
      reference :deleted_by_user, on_delete: :restrict, on_update: :restrict
    end
  end

  archive do
    attribute :deleted_at
    base_filter? true
    exclude_destroy_actions [:hard_destroy]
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

    create :create_store do
      accept [:name, :admin_family_id, :color]
      argument :address, AddressInput

      validate {ReferencesVisible, attribute: :admin_family_id, resource: Family},
        where: changing(:admin_family_id)

      change {ApplyOwnerAddress, owner: :store_id}

      change {InvariantHolds,
              code: Codes.store_admin_family_or_address_required(),
              fields: [:admin_family_id],
              violations: &Invariants.store_without_admin_family_or_address/1}
    end

    update :update_store do
      require_atomic? false
      accept [:name, :admin_family_id, :color]
      argument :address, AddressInput

      validate {ReferencesVisible, attribute: :admin_family_id, resource: Family},
        where: changing(:admin_family_id)

      change set_context(%{skip_scope_recheck?: true})
      change {RecheckAfterUpdate, skippable?: false}
      change {ApplyOwnerAddress, owner: :store_id}

      change {InvariantHolds,
              code: Codes.store_admin_family_or_address_required(),
              fields: [:admin_family_id],
              violations: &Invariants.store_without_admin_family_or_address/1}
    end

    destroy :destroy do
      primary? true
      require_atomic? false
      change {StampActor, attribute: :deleted_by}
    end

    destroy :hard_destroy do
      require_atomic? false
    end
  end

  changes do
    change {RecordEdit, table: "stores"}, on: [:create, :update, :destroy]
  end

  policies do
    bypass System do
      authorize_if always()
    end

    policy action_type(:read) do
      authorize_if {InScope, access: :read}
    end

    policy action(:create_store) do
      authorize_if {InScope, access: :edit}
    end

    policy action(:destroy) do
      authorize_if {ApprovedWithPermission, name: "deleteData"}
    end

    policy action(:destroy) do
      authorize_if {InScope, access: :edit}
    end

    policy action(:destroy) do
      authorize_if {RelatedInScope, path: :admin_family, entity: :family, access: :edit}
      authorize_if actor_attribute_equals(:write_all?, true)
    end

    policy action(:hard_destroy) do
      forbid_if always()
    end
  end

  attributes do
    attribute :id, :uuid,
      primary_key?: true,
      allow_nil?: false,
      default: &Ash.UUIDv7.generate/0,
      public?: true

    attribute :name, Text, allow_nil?: false, public?: true
    attribute :admin_family_id, :uuid, source: :admin_family, public?: true
    attribute :color, :integer, public?: true
    attribute :photo_updated_at, AshPostgres.TimestamptzUsec, public?: true
    attribute :blurhash, Text, public?: true
    attribute :deleted_at, AshPostgres.TimestamptzUsec
    attribute :deleted_by, :uuid
  end

  relationships do
    belongs_to :admin_family, Family, define_attribute?: false, public?: true

    belongs_to :deleted_by_user, User,
      source_attribute: :deleted_by,
      destination_attribute: :uid,
      define_attribute?: false

    has_one :address, Address, destination_attribute: :store_id, public?: true

    has_one :latest_edit, LatestEdit,
      destination_attribute: :record_id,
      filter: expr(table == "stores"),
      public?: true

    has_many :edits, Edit,
      destination_attribute: :record_id,
      filter: expr(table == "stores"),
      public?: true

    has_one :latest_visit, LatestVisit,
      destination_attribute: :record_id,
      filter: expr(table == "stores"),
      public?: true

    has_many :visits, Visit,
      destination_attribute: :record_id,
      filter: expr(table == "stores"),
      public?: true
  end

  calculations do
    calculate :user_can_edit, :boolean, {UserCanEdit, entity: :store},
      allow_nil?: false,
      public?: true

    calculate :within_polygon,
              :boolean,
              {IntersectsGeography,
               attribute: :geolocation, argument: :polygon, through: :address} do
      argument :polygon, Geography, allow_nil?: false
      public? true
    end
  end

  aggregates do
    first :address_area_name, [:address, :area], :name, public?: true
    first :address_street_name, [:address, :street], :name, public?: true
    first :address_district_name, [:address, :district], :name, public?: true
    first :address_full_address_text, :address, :full_address_text, public?: true
    first :address_house_code, :address, :house_code, public?: true
    first :address_substreet_name, :address, :substreet_name, public?: true
    first :address_special_landmark, :address, :special_landmark, public?: true
    first :address_storey_number, :address, :storey_number, public?: true
    first :address_apartment_number, :address, :apartment_number, public?: true
    first :address_geolocation, :address, :geolocation, public?: true
    first :address_family_name, [:address, :family], :name, public?: true
    first :address_store_name, [:address, :store], :name, public?: true
    first :admin_family_name, :admin_family, :name, public?: true
    first :last_edit, :latest_edit, :time, public?: true
    first :last_edit_user_name, [:latest_edit, :user], :name, public?: true
  end
end
