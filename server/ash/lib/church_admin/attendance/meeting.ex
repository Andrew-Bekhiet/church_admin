defmodule ChurchAdmin.Attendance.Meeting do
  use Ash.Resource,
    domain: ChurchAdmin.Attendance,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [AshGraphql.Resource],
    fragments: [ChurchAdmin.Filters.RelatedInputFiltersFragment]

  alias ChurchAdmin.Attendance.{AttendanceRecord, MeetingAudience, MeetingDay, RosterEntry}
  alias ChurchAdmin.Attendance.Changes.ClearArchivedDefaultMeeting
  alias ChurchAdmin.Attendance.Validations.StudyYearWithinService
  alias ChurchAdmin.Authz.Changes.RecheckAfterUpdate

  alias ChurchAdmin.Authz.Checks.{
    InScope,
    MayRecordServantsAttendanceInMeeting,
    MeetingWriteGate,
    System
  }

  alias ChurchAdmin.Catalog.StudyYear
  alias ChurchAdmin.Errors.{Codes, ConstraintCodes}
  alias ChurchAdmin.Organization.{Group, Service}
  alias ChurchAdmin.Types.Text

  graphql do
    type :meeting
    keyset_field :keyset

    relationships [:attendance_records, :days, :roster_entries, :service, :group, :study_year]

    queries do
      get :meeting, :read
      list :meetings, :read
    end

    mutations do
      create :create_meeting, :create_meeting
      update :update_meeting, :update_meeting
    end
  end

  postgres do
    schema "history"
    table "meetings"
    repo ChurchAdmin.Repo
    migration_defaults id: ~S[fragment("gen_random_uuid()")]

    migration_types service_study_year: :integer,
                    color: :bigint,
                    auto_attendance_weekday: :smallint

    references do
      reference :group, on_delete: :delete, on_update: :restrict, name: "meetings_group_fkey"
      reference :service, on_delete: :delete, on_update: :restrict, name: "meetings_service_fkey"
      reference :study_year, on_delete: :restrict, on_update: :nothing
    end
  end

  @auto_schedule [
    :auto_attendance_weekday,
    :auto_attendance_start_time,
    :auto_attendance_end_time,
    :auto_communion_start_time,
    :auto_communion_end_time,
    :auto_attendance_records_servants
  ]

  actions do
    read :read do
      primary? true

      pagination keyset?: true,
                 countable: true,
                 required?: false,
                 default_limit: 100,
                 max_page_size: 1000
    end

    create :create_meeting do
      accept [
        :name,
        :audience,
        :color,
        :is_archived,
        :show_kodas_checkbox,
        :service_id,
        :service_study_year,
        :service_gender,
        :group_id
        | @auto_schedule
      ]
    end

    update :update_meeting do
      accept [:name, :audience, :color, :is_archived, :show_kodas_checkbox | @auto_schedule]
      require_atomic? false

      change {RecheckAfterUpdate, check: {MeetingWriteGate, []}}
      change ClearArchivedDefaultMeeting
    end
  end

  policies do
    bypass System do
      authorize_if always()
    end

    policy action_type(:read) do
      authorize_if actor_attribute_equals(:read_all?, true)
      authorize_if {InScope, entity: :meeting, access: :admin}
    end

    policy action_type([:create, :update]) do
      authorize_if MeetingWriteGate
    end

    policy [
      action_type([:create, :update]),
      changing_attributes(auto_attendance_records_servants: [to: true])
    ] do
      authorize_if MayRecordServantsAttendanceInMeeting
    end
  end

  changes do
    change {ConstraintCodes,
            codes: %{
              "meetings_scope_check" => Codes.meeting_service_or_group_required(),
              "meetings_service_properties_check" =>
                Codes.meeting_group_with_service_properties(),
              "meetings_auto_attendance_weekday_and_window_set_together_check" =>
                Codes.meeting_auto_attendance_incomplete(),
              "meetings_auto_communion_window_bounds_set_together_check" =>
                Codes.meeting_auto_communion_incomplete(),
              "meetings_auto_communion_window_requires_attendance_window_check" =>
                Codes.meeting_auto_communion_without_attendance(),
              "meetings_auto_attendance_window_starts_before_it_ends_check" =>
                Codes.meeting_auto_attendance_window_reversed(),
              "meetings_auto_communion_window_starts_before_it_ends_check" =>
                Codes.meeting_auto_communion_window_reversed(),
              "meetings_auto_communion_and_attendance_windows_disjoint_check" =>
                Codes.meeting_auto_windows_overlap(),
              "iso_weekday_between_monday_1_and_sunday_7_check" =>
                Codes.meeting_auto_attendance_weekday_out_of_range()
            }},
           on: [:create, :update]
  end

  validations do
    validate StudyYearWithinService, on: [:create, :update]
  end

  attributes do
    attribute :id, :uuid,
      primary_key?: true,
      allow_nil?: false,
      default: &Ash.UUIDv7.generate/0,
      public?: true

    attribute :name, Text, allow_nil?: false, public?: true
    attribute :service_id, :uuid, public?: true
    attribute :service_study_year, :integer, public?: true
    attribute :service_gender, :boolean, public?: true
    attribute :group_id, :uuid, public?: true

    attribute :audience, MeetingAudience,
      allow_nil?: false,
      default: :persons_and_servants,
      public?: true

    attribute :is_archived, :boolean, allow_nil?: false, default: false, public?: true
    attribute :color, :integer, public?: true
    attribute :show_kodas_checkbox, :boolean, allow_nil?: false, default: true, public?: true
    attribute :auto_attendance_weekday, :integer, public?: true
    attribute :auto_attendance_start_time, :time, public?: true
    attribute :auto_attendance_end_time, :time, public?: true
    attribute :auto_communion_start_time, :time, public?: true
    attribute :auto_communion_end_time, :time, public?: true

    attribute :auto_attendance_records_servants, :boolean,
      allow_nil?: false,
      default: false,
      public?: true
  end

  relationships do
    belongs_to :group, Group, define_attribute?: false, public?: true
    belongs_to :service, Service, define_attribute?: false, public?: true

    belongs_to :study_year, StudyYear,
      source_attribute: :service_study_year,
      destination_attribute: :order,
      define_attribute?: false,
      public?: true

    has_many :attendance_records, AttendanceRecord,
      destination_attribute: :meeting_id,
      public?: true

    has_many :days, MeetingDay, destination_attribute: :meeting_id, public?: true
    has_many :roster_entries, RosterEntry, destination_attribute: :meeting_id, public?: true
  end

  calculations do
    calculate :held_days,
              {:array, :date},
              expr(
                fragment(
                  "array(select distinct held.day from history.meeting_days as held where held.meeting_id = ? and held.day between ? and ? order by held.day)",
                  id,
                  ^arg(:from),
                  ^arg(:to)
                )
              ) do
      public? true
      argument :from, :date, allow_nil?: false
      argument :to, :date, allow_nil?: false
    end
  end

  aggregates do
    first :service_name, :service, :name, public?: true
    first :group_name, :group, :name, public?: true
    first :study_year_order, :study_year, :order, public?: true
  end
end
