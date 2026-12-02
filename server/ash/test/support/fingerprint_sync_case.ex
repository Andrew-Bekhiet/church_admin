defmodule ChurchAdmin.FingerprintSyncCase do
  @moduledoc """
  Fixtures for the fingerprint sync, after master's functions tests: scheduled
  meetings, members and servants with linked employee codes, and readers for
  what the sync stored. Times are `"HH:MM"` Cairo wall clocks.
  """

  use ExUnit.CaseTemplate

  import Ecto.Query

  alias ChurchAdmin.Attendance.AttendanceRecord
  alias ChurchAdmin.{Factory, Repo}
  alias ChurchAdmin.People.PersonFingerprintId

  using do
    quote do
      import ChurchAdmin.FingerprintSyncCase
    end
  end

  setup tags do
    ChurchAdmin.DataCase.setup_sandbox(tags)
    ensure_fingerprint_bot!()
    :ok
  end

  @doc """
  The baseline's fingerprint bot user, seeded again when a test that
  truncates `auth.users_data` (`ChurchAdmin.LiveCase`) removed it.
  """
  def ensure_fingerprint_bot! do
    Repo.query!("""
    insert into auth.users_data (name, auth_id, user_type)
    select 'بصمة الحضور', 'non-human:fingerprint_bot', 'fingerprint_bot'
    where not exists (select 1 from auth.users_data where user_type = 'fingerprint_bot')
    """)
  end

  def seed_service!, do: Factory.service!()

  def seed_meeting_without_schedule!(service), do: Factory.meeting!(service_id: service.id)

  @doc """
  A meeting of `service` (a new one unless given) with an automatic schedule:
  `iso_weekday`, `attendance: {start, end}`, and optionally `communion:
  {start, end}`, `records_servants` and `archived`.
  """
  def seed_scheduled_meeting!(schedule, service \\ nil) do
    service = service || seed_service!()
    {attendance_start, attendance_end} = Keyword.fetch!(schedule, :attendance)
    {communion_start, communion_end} = Keyword.get(schedule, :communion, {nil, nil})

    meeting =
      Factory.meeting!(
        service_id: service.id,
        auto_attendance_weekday: Keyword.fetch!(schedule, :iso_weekday),
        auto_attendance_start_time: wall_clock_time(attendance_start),
        auto_attendance_end_time: wall_clock_time(attendance_end),
        auto_communion_start_time: wall_clock_time(communion_start),
        auto_communion_end_time: wall_clock_time(communion_end),
        auto_attendance_records_servants: Keyword.get(schedule, :records_servants, false),
        is_archived: Keyword.get(schedule, :archived, false)
      )

    %{meeting: meeting, service: service}
  end

  defp wall_clock_time(nil), do: nil

  defp wall_clock_time(<<_hours_and_minutes::binary-size(5)>> = time),
    do: wall_clock_time(time <> ":00")

  defp wall_clock_time(time), do: Time.from_iso8601!(time)

  def seed_human_user! do
    user = Factory.user!()
    Factory.permissions!(user, ["approved"])
    user
  end

  def link_new_employee_code!(person) do
    employee_code = "code-#{Ecto.UUID.generate()}"

    Ash.Seed.seed!(PersonFingerprintId, %{
      person_id: person.id,
      employee_code: employee_code,
      added_by: seed_human_user!().uid
    })

    employee_code
  end

  def seed_member_with_employee_code!(service) do
    person = Factory.person!()
    Factory.in_service!(person, service)
    %{person: person, employee_code: link_new_employee_code!(person)}
  end

  def make_servant_of!(service, person) do
    user = seed_human_user!()
    Factory.grant!(user, :service, service.id)
    Ash.Seed.update!(person, %{uid: user.uid})
    user
  end

  def seed_servant_only_on!(service) do
    servant = seed_member_with_employee_code!(seed_service!())
    make_servant_of!(service, servant.person)
    servant
  end

  def soft_delete_person!(person), do: Ash.Seed.update!(person, %{deleted_at: DateTime.utc_now()})

  def record_attendance_by_hand!(meeting, person, at, recorded_by) do
    Ash.Seed.seed!(AttendanceRecord, %{
      meeting_id: meeting.id,
      person_id: person.id,
      datetime: at,
      recorded_by: recorded_by.uid
    })
  end

  @doc "The person's attendance, by meeting then role, with times in whole seconds."
  def attendance_of(person) do
    query =
      from(record in "attendance_history",
        prefix: "history",
        where: record.person_id == type(^person.id, :binary_id),
        order_by: [record.meeting_id, record.as_servant],
        select: %{
          meeting_id: type(record.meeting_id, :binary_id),
          as_servant: record.as_servant,
          at: record.datetime,
          recorded_by: type(record.recorded_by, :binary_id)
        }
      )

    for record <- Repo.all(query), do: %{record | at: in_whole_seconds(record.at)}
  end

  def communion_days_of(person) do
    query =
      from(kodas in "kodas_history",
        prefix: "history",
        where: kodas.person_id == type(^person.id, :binary_id),
        order_by: kodas.day_id,
        select: kodas.day_id
      )

    Repo.all(query)
  end

  def fingerprint_bot_uid do
    query =
      from(user in "users_data",
        prefix: "auth",
        where: user.user_type == "fingerprint_bot",
        select: type(user.uid, :binary_id)
      )

    Repo.one!(query)
  end

  def last_synced_at do
    query =
      from(status in "fingerprint_sync_status",
        prefix: "operations",
        select: status.last_synced_at
      )

    in_whole_seconds(Repo.one(query))
  end

  defp in_whole_seconds(nil), do: nil
  defp in_whole_seconds(%DateTime{} = at), do: DateTime.truncate(at, :second)

  defp in_whole_seconds(%NaiveDateTime{} = at),
    do: at |> DateTime.from_naive!("Etc/UTC") |> DateTime.truncate(:second)

  def punch(employee_code, punched_at_cairo_time) do
    %{
      "employeeCode" => employee_code,
      "punchedAtCairoTime" => punched_at_cairo_time,
      "terminalSerial" => "test-terminal"
    }
  end
end
