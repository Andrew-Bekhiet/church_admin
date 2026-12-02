defmodule ChurchAdmin.People.PersonFingerprintId do
  @moduledoc """
  A BioTime employee code linked to a person, so the fingerprint sync records
  that person's punches. Holders of `manageFingerprintIds` read, add and
  remove the codes of the persons they may edit.
  """

  use Ash.Resource,
    domain: ChurchAdmin.People,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [AshGraphql.Resource],
    fragments: [ChurchAdmin.Filters.RelatedInputFiltersFragment]

  alias ChurchAdmin.Accounts.User
  alias ChurchAdmin.Authz.Checks.{ApprovedWithPermission, RelatedInScope, System}
  alias ChurchAdmin.Changes.StampActor
  alias ChurchAdmin.Errors.{Codes, ConstraintCodes}
  alias ChurchAdmin.People.Person
  alias ChurchAdmin.Types.Text

  graphql do
    type :person_fingerprint_id
    keyset_field :keyset

    relationships [:person, :added_by_user]

    queries do
      list :person_fingerprint_ids, :read
    end

    mutations do
      create :add_person_fingerprint_id, :add_person_fingerprint_id

      destroy :remove_person_fingerprint_id, :remove_person_fingerprint_id,
        modify_resolution:
          {ChurchAdminWeb.Graphql.LoadDestroyedRecordSelection, :load_selection, []}
    end
  end

  postgres do
    table "persons_fingerprint_ids"
    repo ChurchAdmin.Repo

    migration_defaults id: ~S[fragment("gen_random_uuid()")],
                       added_at: ~S[fragment("now()")]

    identity_index_names unique_employee_code: "persons_fingerprint_ids_employee_code_key"

    references do
      reference :person, on_delete: :delete, on_update: :update
      reference :added_by_user, on_delete: :restrict, on_update: :update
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

    create :add_person_fingerprint_id do
      description "Links a BioTime employee code to the person, so the fingerprint sync records their punches."
      accept [:person_id, :employee_code]

      change {StampActor, attribute: :added_by}
    end

    destroy :remove_person_fingerprint_id do
      description "Unlinks the BioTime employee code from its person."
      primary? true
    end
  end

  policies do
    bypass System do
      authorize_if always()
    end

    policy always() do
      authorize_if {ApprovedWithPermission, name: "manageFingerprintIds"}
    end

    policy always() do
      authorize_if {RelatedInScope, path: :person, entity: :person, access: :edit}
    end
  end

  changes do
    change {ConstraintCodes,
            codes: %{
              "persons_fingerprint_ids_employee_code_key" =>
                Codes.fingerprint_employee_code_taken(),
              "fingerprint_employee_code_not_blank_and_trimmed_check" =>
                Codes.fingerprint_employee_code_invalid(),
              "persons_fingerprint_ids_person_id_fkey" => Codes.person_not_found()
            }},
           on: :create
  end

  attributes do
    attribute :id, :uuid,
      primary_key?: true,
      allow_nil?: false,
      default: &Ash.UUIDv7.generate/0,
      public?: true

    attribute :person_id, :uuid, allow_nil?: false, public?: true
    attribute :employee_code, Text, allow_nil?: false, public?: true

    attribute :added_at, AshPostgres.TimestamptzUsec,
      allow_nil?: false,
      default: &DateTime.utc_now/0,
      writable?: false,
      public?: true

    attribute :added_by, :uuid, allow_nil?: false, public?: true
  end

  relationships do
    belongs_to :person, Person, define_attribute?: false, public?: true

    belongs_to :added_by_user, User,
      source_attribute: :added_by,
      destination_attribute: :uid,
      define_attribute?: false,
      public?: true
  end

  identities do
    identity :unique_employee_code, [:employee_code]
  end
end
