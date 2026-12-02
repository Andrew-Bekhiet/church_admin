defmodule ChurchAdmin.Attendance.FingerprintSync.RecordPunches do
  @moduledoc """
  Records a batch of BioTime punches as the fingerprint bot and marks the
  sync time, then reports what became of each punch. Punches too old, from
  the future, malformed or with an employee code linked to no live person
  are skipped and counted; the rest are matched against their person's
  automatic windows by `ChurchAdmin.Attendance.FingerprintSync.PresenceRecords`.
  """

  require Ash.Query
  require Logger

  alias ChurchAdmin.Attendance.FingerprintSync.{
    BiotimeClockDrift,
    PresenceRecords,
    PunchAge,
    PunchesRequest
  }

  alias ChurchAdmin.Authz.Actor
  alias ChurchAdmin.Operations.FingerprintSyncStatus
  alias ChurchAdmin.People.PersonFingerprintId

  @type report :: %{
          matched_a_window: non_neg_integer(),
          matched_no_window: non_neg_integer(),
          ignored_malformed: non_neg_integer(),
          ignored_too_old: non_neg_integer(),
          ignored_in_future: non_neg_integer(),
          ignored_unlinked_employee_code: non_neg_integer()
        }

  @spec record_and_mark_synced(PunchesRequest.t(), DateTime.t()) ::
          {:ok, report()} | {:error, term()}
  def record_and_mark_synced(%{biotime_server_local_time: local_time, punches: punches}, now) do
    warn_unless_biotime_clock_is_known_to_match_cairo_time(local_time, now)

    well_formed_punches = PunchesRequest.well_formed_punches(punches)
    punches_by_age = punches_by_age_at(well_formed_punches, now)

    with {:ok, presences} <- presences_of_linked_punches(punches_by_age.accepted),
         {:ok, window_matches} <- PresenceRecords.record_in_candidate_windows(presences) do
      mark_synced_unless_a_later_sync_is_recorded(now)

      {:ok,
       Map.merge(window_matches, %{
         ignored_malformed: length(punches) - length(well_formed_punches),
         ignored_too_old: length(punches_by_age.too_old),
         ignored_in_future: length(punches_by_age.in_future),
         ignored_unlinked_employee_code: length(punches_by_age.accepted) - length(presences)
       })}
    end
  end

  defp warn_unless_biotime_clock_is_known_to_match_cairo_time(local_time, now) do
    drift = BiotimeClockDrift.drift_from_cairo_wall_clock(local_time, now)

    unless BiotimeClockDrift.known_to_be_within_tolerated_drift?(drift) do
      Logger.warning(
        "BioTime server clock differs from Cairo time by minutes: #{minutes_of(drift)}"
      )
    end
  end

  defp minutes_of({:ok, seconds}), do: round(seconds / 60)
  defp minutes_of(:unreadable), do: "unknown, the server time is unreadable or carries a zone"

  defp punches_by_age_at(punches, now) do
    initial = %{accepted: [], too_old: [], in_future: []}

    punches
    |> Enum.reduce(initial, fn punch, by_age ->
      age = PunchAge.punch_age_at(punch.punched_at, now)
      warn_about_punch_of_age(age, punch)
      Map.update!(by_age, age, &[punch | &1])
    end)
    |> Map.new(fn {age, punches} -> {age, Enum.reverse(punches)} end)
  end

  defp warn_about_punch_of_age(:too_old, punch),
    do: Logger.warning("Ignored a punch older than the limit: #{describe(punch)}")

  defp warn_about_punch_of_age(:in_future, punch),
    do: Logger.warning("Ignored a punch from the future: #{describe(punch)}")

  defp warn_about_punch_of_age(:accepted, _punch), do: :ok

  defp describe(punch), do: "#{DateTime.to_iso8601(punch.punched_at)} #{punch.terminal_serial}"

  defp presences_of_linked_punches([]), do: {:ok, []}

  defp presences_of_linked_punches(punches) do
    employee_codes = punches |> Enum.map(& &1.employee_code) |> Enum.uniq()

    PersonFingerprintId
    |> Ash.Query.filter(employee_code in ^employee_codes and is_nil(person.deleted_at))
    |> Ash.read(actor: Actor.system(), page: false)
    |> case do
      {:ok, links} ->
        person_ids_by_employee_code = Map.new(links, &{&1.employee_code, &1.person_id})
        {:ok, Enum.flat_map(punches, &presence_if_linked(&1, person_ids_by_employee_code))}

      {:error, error} ->
        {:error, error}
    end
  end

  defp presence_if_linked(punch, person_ids_by_employee_code) do
    case Map.fetch(person_ids_by_employee_code, punch.employee_code) do
      {:ok, person_id} ->
        [%{person_id: person_id, at: punch.punched_at}]

      :error ->
        Logger.warning(
          "Skipped a punch with an unlinked fingerprint ID: #{punch.employee_code} #{punch.terminal_serial}"
        )

        []
    end
  end

  defp mark_synced_unless_a_later_sync_is_recorded(now) do
    FingerprintSyncStatus
    |> Ash.Changeset.for_create(
      :mark_synced_unless_a_later_sync_is_recorded,
      %{last_synced_at: now},
      actor: Actor.system()
    )
    |> Ash.create()
    |> case do
      {:ok, _status} -> :ok
      {:error, error} -> log_failed_sync_mark(error)
    end
  rescue
    error -> log_failed_sync_mark(error)
  end

  defp log_failed_sync_mark(error) do
    Logger.error("Recorded the punches but failed to mark the sync time: #{inspect(error)}")
  end
end
