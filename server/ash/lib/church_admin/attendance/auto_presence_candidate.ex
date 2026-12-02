defmodule ChurchAdmin.Attendance.AutoPresenceCandidate do
  @moduledoc """
  A window in which a punch by the person records them in a meeting: one row
  per roster entry of a live meeting with an automatic schedule, and per
  window (`attendance`, or `communion` when the meeting has one). Only the
  fingerprint sync reads it, as the system.
  """

  use Ash.Resource,
    domain: ChurchAdmin.Attendance,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    primary_read_warning?: false

  alias ChurchAdmin.Authz.Checks.System
  alias ChurchAdmin.Types.Text

  postgres do
    migrate? false
    schema "history"
    table "meeting_auto_presence_candidates"
    repo ChurchAdmin.Repo
  end

  actions do
    defaults [:read]
  end

  policies do
    bypass System do
      authorize_if always()
    end
  end

  attributes do
    attribute :person_id, :uuid, primary_key?: true, allow_nil?: false
    attribute :meeting_id, :uuid, primary_key?: true, allow_nil?: false
    attribute :as_servant, :boolean, primary_key?: true, allow_nil?: false
    attribute :window_kind, Text, primary_key?: true, allow_nil?: false
    attribute :iso_weekday, :integer, allow_nil?: false
    attribute :window_start_time, :time, allow_nil?: false
    attribute :window_end_time, :time, allow_nil?: false
  end
end
