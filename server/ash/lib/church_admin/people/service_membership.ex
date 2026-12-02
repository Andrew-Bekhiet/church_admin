defmodule ChurchAdmin.People.ServiceMembership do
  use Ash.Resource,
    domain: ChurchAdmin.People,
    data_layer: AshPostgres.DataLayer,
    fragments: [
      ChurchAdmin.Filters.RelatedInputFiltersFragment,
      ChurchAdmin.Archival.HideRecordsOfArchivedPerson
    ],
    extensions: [AshGraphql.Resource]

  alias ChurchAdmin.Organization.Service
  alias ChurchAdmin.Authz.Checks.{CreatedInCommand, RelatedInScope, System}
  alias ChurchAdmin.History.Changes.RecordEdit
  alias ChurchAdmin.People.Person

  graphql do
    type :service_membership
    keyset_field :keyset

    relationships [:person, :service]

    queries do
      list :service_memberships, :read
    end
  end

  postgres do
    table "persons_services"
    repo ChurchAdmin.Repo
    migration_defaults rel_id: ~S[fragment("gen_random_uuid()")]
    identity_index_names unique_person_id_service_id: "persons_services_person_id_service_id_key"

    references do
      reference :person, on_delete: :delete, on_update: :restrict
      reference :service, on_delete: :delete, on_update: :restrict
    end
  end

  actions do
    read :read do
      primary? true

      pagination keyset?: true,
                 countable: true,
                 required?: false,
                 default_limit: 100,
                 max_page_size: 100
    end

    create :join_service do
      accept [:person_id, :service_id]

      change {RecordEdit, record_id: [{"services", :service_id}, {"persons", :person_id}]}
    end

    destroy :leave_service
  end

  policies do
    bypass System do
      authorize_if always()
    end

    policy action_type(:read) do
      authorize_if {RelatedInScope, path: :person, entity: :person, access: :read}
    end

    policy action_type(:read) do
      authorize_if {RelatedInScope, path: :service, entity: :service, access: :read}
    end

    policy action_type(:create) do
      authorize_if {RelatedInScope, path: :person, entity: :person, access: :edit}
      forbid_unless {CreatedInCommand, attribute: :person_id, kind: :person}
      authorize_if {RelatedInScope, path: :service, entity: :service, access: :edit}
    end

    policy action_type(:destroy) do
      authorize_if actor_attribute_equals(:write_all?, true)
      forbid_unless {RelatedInScope, path: :service, entity: :service, access: :edit}
      authorize_if {RelatedInScope, path: :person, entity: :person, access: :edit}
      authorize_if expr(is_outside_service_study_years)
    end
  end

  attributes do
    attribute :person_id, :uuid, allow_nil?: false, public?: true
    attribute :service_id, :uuid, allow_nil?: false, public?: true

    attribute :rel_id, :uuid,
      primary_key?: true,
      allow_nil?: false,
      default: &Ash.UUIDv7.generate/0
  end

  relationships do
    belongs_to :person, Person, define_attribute?: false, public?: true
    belongs_to :service, Service, define_attribute?: false, public?: true
  end

  calculations do
    calculate :is_outside_service_study_years,
              :boolean,
              expr(
                not exists(
                  person,
                  is_nil(study_year_id) or
                    (is_nil(parent(service.study_year_from_id)) and
                       is_nil(parent(service.study_year_to_id))) or
                    (parent(service.study_year_from_id) <= study_year_id and
                       parent(service.study_year_to_id) >= study_year_id)
                )
              ),
              allow_nil?: false,
              public?: true
  end

  aggregates do
    first :service_name, :service, :name, public?: true
  end

  identities do
    identity :unique_person_id_service_id, [:person_id, :service_id]
  end
end
