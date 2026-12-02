defmodule ChurchAdmin.People.Person do
  use Ash.Resource,
    domain: ChurchAdmin.People,
    data_layer: AshPostgres.DataLayer,
    extensions: [AshGraphql.Resource, AshArchival.Resource],
    fragments: [
      ChurchAdmin.Filters.RelatedInputFiltersFragment,
      ChurchAdmin.Authz.Fragments.ScopedEntity,
      ChurchAdmin.Archival.HideArchived,
      ChurchAdmin.Files.RecordsPhoto,
      ChurchAdmin.People.Person.Commands
    ]

  alias ChurchAdmin.Accounts.User

  alias ChurchAdmin.Activity.{
    Call,
    Confession,
    Edit,
    Kodas,
    LatestCall,
    LatestConfession,
    LatestEdit,
    LatestKodas,
    LatestVisit,
    Visit
  }

  alias ChurchAdmin.Attendance.AttendanceRecord
  alias ChurchAdmin.Authz.Calculations.UserCanEdit
  alias ChurchAdmin.Authz.Checks.{InScope, System}

  alias ChurchAdmin.Catalog.{
    Church,
    College,
    Father,
    Hobby,
    Job,
    MaritalStatus,
    PersonState,
    PersonType,
    Qualification,
    School,
    ShammasLevel,
    StudyYear,
    Tag,
    WorkStatus
  }

  alias ChurchAdmin.DataQuality.DataCheck
  alias ChurchAdmin.Organization.{Class, Group, Service}

  alias ChurchAdmin.People.{
    ClassMembership,
    Contact,
    Family,
    GroupMembership,
    MainContact,
    PersonHobby,
    PersonTag,
    ResolvedContact,
    ServiceMembership
  }

  alias ChurchAdmin.People.Person.Changes.SyncLinkedUser
  alias ChurchAdmin.People.Person.Invariants
  alias ChurchAdmin.People.Person.Validations.{CallerMayRelinkUser, LinkedUserIsHuman}

  alias ChurchAdmin.Errors.Codes
  alias ChurchAdmin.History.Changes.RecordEdit
  alias ChurchAdmin.Places.{Address, Store}
  alias ChurchAdmin.Types.Text
  alias ChurchAdmin.Validations.InvariantHolds

  graphql do
    type :person
    keyset_field :keyset

    relationships [
      :family,
      :address,
      :user,
      :service_memberships,
      :group_memberships,
      :class_memberships,
      :data_check,
      :attendance_records,
      :contacts,
      :hobbies,
      :tags,
      :family_contacts,
      :main_contact,
      :searchable_phones,
      :church,
      :college,
      :father,
      :job,
      :person_type,
      :qualification,
      :school,
      :serving_church,
      :shammas_level,
      :state,
      :store,
      :study_year,
      :latest_call,
      :latest_confession,
      :latest_kodas,
      :latest_edit,
      :latest_visit,
      :calls,
      :confessions,
      :kodases,
      :edits,
      :visits
    ]

    queries do
      get :person, :read
      list :persons, :read
    end

    mutations do
      create :create_person, :create_person
      update :update_person, :update_person
      update :record_person_spiritual_days, :record_person_spiritual_days

      destroy :delete_person, :destroy,
        modify_resolution:
          {ChurchAdminWeb.Graphql.LoadDestroyedRecordSelection, :load_selection, []}
    end
  end

  postgres do
    table "persons"
    repo ChurchAdmin.Repo
    migration_defaults id: ~S[fragment("gen_random_uuid()")]
    migration_types study_year_id: :smallint, color: :bigint
    identity_index_names unique_uid: "persons_uid_key"

    references do
      reference :church, on_delete: :restrict, on_update: :restrict, deferrable: :initially
      reference :college, on_delete: :restrict, on_update: :restrict, deferrable: :initially
      reference :deleted_by_user, on_delete: :restrict, on_update: :restrict
      reference :family, on_delete: :delete, on_update: :restrict, deferrable: :initially
      reference :father, on_delete: :restrict, on_update: :restrict, deferrable: :initially

      reference :job,
        on_delete: :restrict,
        on_update: :restrict,
        name: "persons_job_fkey",
        deferrable: :initially

      reference :marital_status_option, on_delete: :restrict, on_update: :restrict

      reference :person_type,
        on_delete: :restrict,
        on_update: :restrict,
        name: "persons_person_type_fkey",
        deferrable: :initially

      reference :qualification,
        on_delete: :restrict,
        on_update: :restrict,
        name: "persons_qualification_fkey",
        deferrable: :initially

      reference :school, on_delete: :restrict, on_update: :restrict, deferrable: :initially

      reference :serving_church,
        on_delete: :restrict,
        on_update: :restrict,
        name: "persons_serving_church_fkey"

      reference :shammas_level,
        on_delete: :restrict,
        on_update: :restrict,
        name: "persons_shammas_level_fkey",
        deferrable: :initially

      reference :state,
        on_delete: :restrict,
        on_update: :restrict,
        name: "persons_state_fkey",
        deferrable: :initially

      reference :store, on_delete: :nilify, on_update: :restrict, deferrable: :initially
      reference :study_year, on_delete: :restrict, on_update: :update, deferrable: :initially
      reference :user, on_delete: :nilify, on_update: :restrict, deferrable: :initially
      reference :work_status_option, on_delete: :nothing, on_update: :nothing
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

    update :advance_study_year do
      accept [:study_year_id]
      require_atomic? false
    end

    update :graduate do
      require_atomic? false
      change set_attribute(:study_year_id, nil)

      change atomic_update(
               :work_status,
               expr(if work_status == "student", do: "unemployed", else: work_status)
             )
    end

    create :create_for_user do
      description "The servant person of a user an account command creates; the Person commands own every other write."
      accept [:name, :gender, :uid]
      change set_attribute(:is_servant, true)

      change {InvariantHolds,
              code: Codes.person_container_required(), violations: &Invariants.unanchored/1}
    end

    update :set_user do
      description "Links the person to a user, or unlinks it with a nil uid."
      accept [:uid]
      require_atomic? false
      validate CallerMayRelinkUser, before_action?: true
      validate LinkedUserIsHuman, before_action?: true

      change {InvariantHolds,
              code: Codes.person_container_required(), violations: &Invariants.unanchored/1}
    end
  end

  changes do
    change {RecordEdit, table: "persons"},
      on: [:create, :update, :destroy],
      where: [negate(action_is(:record_person_spiritual_days))]

    change set_attribute(:is_servant, true),
      on: [:create, :update],
      where: [present(:uid), changing(:uid)]

    change SyncLinkedUser, on: [:create, :update]
  end

  policies do
    bypass System do
      authorize_if always()
    end

    policy action_type(:read) do
      authorize_if {InScope, access: :read}
    end
  end

  attributes do
    attribute :id, :uuid,
      primary_key?: true,
      allow_nil?: false,
      default: &Ash.UUIDv7.generate/0,
      public?: true

    attribute :name, Text, allow_nil?: false, public?: true
    attribute :birthdate, :date, public?: true
    attribute :gender, :boolean, allow_nil?: false, default: true, public?: true
    attribute :is_shammas, :boolean, allow_nil?: false, default: false, public?: true
    attribute :shammas_level_id, :uuid, public?: true
    attribute :school_id, :uuid, public?: true
    attribute :college_id, :uuid, public?: true
    attribute :church_id, :uuid, public?: true
    attribute :father_id, :uuid, public?: true
    attribute :is_student, :boolean, default: false, public?: true
    attribute :job_id, :uuid, public?: true
    attribute :job_description, Text, public?: true
    attribute :qualification_id, :uuid, public?: true
    attribute :person_type_id, :uuid, public?: true
    attribute :state_id, :uuid, public?: true
    attribute :is_servant, :boolean, allow_nil?: false, default: false, public?: true
    attribute :notes, Text, public?: true
    attribute :uid, :uuid, public?: true
    attribute :family_id, :uuid, public?: true
    attribute :store_id, :uuid, public?: true
    attribute :study_year_id, :integer, public?: true
    attribute :color, :integer, public?: true
    attribute :photo_updated_at, AshPostgres.TimestamptzUsec, public?: true
    attribute :blurhash, Text, public?: true
    attribute :work_status, Text, public?: true
    attribute :martial_status, Text, allow_nil?: false, default: "single", public?: true
    attribute :serving_church_id, :uuid, public?: true
    attribute :service_type, Text, public?: true
    attribute :deleted_at, AshPostgres.TimestamptzUsec
    attribute :deleted_by, :uuid
  end

  relationships do
    belongs_to :church, Church, define_attribute?: false, public?: true
    belongs_to :college, College, define_attribute?: false, public?: true

    belongs_to :deleted_by_user, User,
      source_attribute: :deleted_by,
      destination_attribute: :uid,
      define_attribute?: false

    belongs_to :family, Family, define_attribute?: false, public?: true
    belongs_to :father, Father, define_attribute?: false, public?: true
    belongs_to :job, Job, define_attribute?: false, public?: true

    belongs_to :marital_status_option, MaritalStatus,
      source_attribute: :martial_status,
      destination_attribute: :name,
      define_attribute?: false

    belongs_to :person_type, PersonType, define_attribute?: false, public?: true
    belongs_to :qualification, Qualification, define_attribute?: false, public?: true
    belongs_to :school, School, define_attribute?: false, public?: true
    belongs_to :serving_church, Church, define_attribute?: false, public?: true
    belongs_to :shammas_level, ShammasLevel, define_attribute?: false, public?: true
    belongs_to :state, PersonState, define_attribute?: false, public?: true
    belongs_to :store, Store, define_attribute?: false, public?: true

    belongs_to :study_year, StudyYear,
      destination_attribute: :order,
      define_attribute?: false,
      public?: true

    belongs_to :user, User,
      source_attribute: :uid,
      destination_attribute: :uid,
      define_attribute?: false,
      public?: true

    belongs_to :work_status_option, WorkStatus,
      source_attribute: :work_status,
      destination_attribute: :name,
      define_attribute?: false

    has_one :address, Address,
      destination_attribute: :family_id,
      source_attribute: :family_id,
      public?: true

    has_one :store_address, Address,
      destination_attribute: :store_id,
      source_attribute: :store_id

    has_many :family_members, __MODULE__,
      destination_attribute: :family_id,
      source_attribute: :family_id

    has_one :data_check, DataCheck,
      destination_attribute: :family_id,
      source_attribute: :family_id,
      public?: true

    has_one :main_contact, MainContact, destination_attribute: :person_id, public?: true
    has_one :latest_call, LatestCall, destination_attribute: :person_id, public?: true
    has_one :latest_confession, LatestConfession, destination_attribute: :person_id, public?: true
    has_one :latest_kodas, LatestKodas, destination_attribute: :person_id, public?: true

    has_one :latest_edit, LatestEdit,
      destination_attribute: :record_id,
      filter: expr(table == "persons"),
      public?: true

    has_many :edits, Edit,
      destination_attribute: :record_id,
      filter: expr(table == "persons"),
      public?: true

    has_one :latest_visit, LatestVisit,
      destination_attribute: :record_id,
      filter: expr(table == "persons"),
      public?: true

    has_many :visits, Visit,
      destination_attribute: :record_id,
      filter: expr(table == "persons"),
      public?: true

    has_many :contacts, Contact, destination_attribute: :person_id, public?: true

    has_many :family_contacts, ResolvedContact,
      destination_attribute: :effective_family_id,
      source_attribute: :family_id,
      public?: true

    has_many :searchable_phones, ResolvedContact,
      no_attributes?: true,
      public?: true,
      filter:
        expr(
          person_id == parent(id) or
            (effective_family_id == parent(family_id) and exists(person_type, is_family_admin))
        )

    has_many :attendance_records, AttendanceRecord,
      destination_attribute: :person_id,
      public?: true

    has_many :calls, Call, destination_attribute: :person_id, public?: true
    has_many :confessions, Confession, destination_attribute: :person_id, public?: true
    has_many :kodases, Kodas, destination_attribute: :person_id, public?: true
    has_many :class_memberships, ClassMembership, destination_attribute: :person_id, public?: true
    has_many :group_memberships, GroupMembership, destination_attribute: :person_id, public?: true

    has_many :service_memberships, ServiceMembership,
      destination_attribute: :person_id,
      public?: true

    many_to_many :classes, Class,
      through: ClassMembership,
      source_attribute_on_join_resource: :person_id,
      destination_attribute_on_join_resource: :class_id,
      public?: true

    many_to_many :groups, Group,
      through: GroupMembership,
      source_attribute_on_join_resource: :person_id,
      destination_attribute_on_join_resource: :group_id,
      public?: true

    many_to_many :services, Service,
      through: ServiceMembership,
      source_attribute_on_join_resource: :person_id,
      destination_attribute_on_join_resource: :service_id,
      public?: true

    many_to_many :hobbies, Hobby,
      through: PersonHobby,
      source_attribute_on_join_resource: :person_id,
      destination_attribute_on_join_resource: :hobby_id,
      public?: true

    many_to_many :tags, Tag,
      through: PersonTag,
      source_attribute_on_join_resource: :person_id,
      destination_attribute_on_join_resource: :tag_id,
      public?: true
  end

  calculations do
    calculate :birthday, :string, expr(fragment("to_char(?, 'MM-DD')", birthdate)), public?: true

    calculate :user_can_edit, :boolean, {UserCanEdit, entity: :person},
      allow_nil?: false,
      public?: true
  end

  aggregates do
    max :last_confession_day, :confessions, :day_id, public?: true
    first :last_confession_day_user_name, [:latest_confession, :user], :name, public?: true
    max :last_kodas_day, :kodases, :day_id, public?: true
    first :last_kodas_day_user_name, [:latest_kodas, :user], :name, public?: true
    max :last_attended_at, :attendance_records, :datetime, public?: true
    max :last_visit_at, :visits, :time, filter: expr(not is_father_visit), public?: true
    first :last_visit_at_user_name, [:latest_visit, :user], :name, public?: true

    first :main_phone, :contacts, :phone, filter: expr(is_main_phone), public?: true

    first :last_edit, :latest_edit, :time, public?: true
    first :last_edit_user_name, [:latest_edit, :user], :name, public?: true
    first :last_call, :latest_call, :time, public?: true
    first :last_call_user_name, [:latest_call, :user], :name, public?: true
    first :family_name, :family, :name, public?: true
    first :user_name, :user, :name, public?: true
    first :store_name, :store, :name, public?: true
    first :church_name, :church, :name, public?: true
    first :serving_church_name, :serving_church, :name, public?: true
    first :college_name, :college, :name, public?: true
    first :school_name, :school, :name, public?: true
    first :father_name, :father, :name, public?: true
    first :job_name, :job, :name, public?: true
    first :qualification_name, :qualification, :name, public?: true
    first :state_name, :state, :name, public?: true
    first :person_type_order, :person_type, :order, public?: true
    first :shammas_level_order, :shammas_level, :order, public?: true
    first :study_year_order, :study_year, :order, public?: true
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
    first :data_check_completeness_percent, :data_check, :completeness_percent, public?: true
    first :data_check_is_complete, :data_check, :is_complete, public?: true
    first :data_check_family_check, :data_check, :family_check, public?: true
    first :data_check_address_check, :data_check, :address_check, public?: true
  end

  identities do
    identity :unique_uid, [:uid]
  end
end
