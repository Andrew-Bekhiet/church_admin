defmodule ChurchAdmin.Attendance.FingerprintSync.PresenceRecords do
  @moduledoc """
  Matches each person's presence against the automatic windows of the
  meetings on their roster, on the Cairo weekday and time of day (start
  inclusive, end exclusive), and records the matches as the fingerprint bot
  in one transaction: attendance per meeting and role, keeping the earliest
  time, and communion once per Cairo day for a presence in a communion window.
  """

  require Ash.Query
  require Logger

  alias ChurchAdmin.Accounts.User
  alias ChurchAdmin.Activity.Kodas
  alias ChurchAdmin.Attendance.{AttendanceRecord, AutoPresenceCandidate}
  alias ChurchAdmin.Attendance.FingerprintSync.CairoWallClock
  alias ChurchAdmin.Authz.Actor

  @written_resources [Kodas, AttendanceRecord]

  @type presence :: %{person_id: String.t(), at: DateTime.t()}
  @type window_matches :: %{
          matched_a_window: non_neg_integer(),
          matched_no_window: non_neg_integer()
        }

  @spec record_in_candidate_windows([presence()]) :: {:ok, window_matches()} | {:error, term()}
  def record_in_candidate_windows([]), do: {:ok, %{matched_a_window: 0, matched_no_window: 0}}

  def record_in_candidate_windows(presences) do
    with {:ok, fingerprint_bot_uid} <- the_one_fingerprint_bot_uid(),
         {:ok, candidates} <- candidates_of(presences) do
      presences_with_candidates = with_candidates_whose_window_holds(presences, candidates)
      Enum.each(presences_with_candidates, &warn_unless_matched_exactly_one_meeting/1)

      with :ok <- write(fingerprint_bot_uid, presences_with_candidates) do
        matched_a_window = Enum.count(presences_with_candidates, &(&1.candidates != []))

        {:ok,
         %{
           matched_a_window: matched_a_window,
           matched_no_window: length(presences_with_candidates) - matched_a_window
         }}
      end
    end
  end

  defp the_one_fingerprint_bot_uid do
    case User
         |> Ash.Query.filter(user_type == "fingerprint_bot")
         |> Ash.read(actor: Actor.system(), page: false) do
      {:ok, [%User{uid: uid}]} -> {:ok, uid}
      {:ok, bots} -> {:error, "Expected one fingerprint bot user, found #{length(bots)}"}
      {:error, error} -> {:error, error}
    end
  end

  defp candidates_of(presences) do
    person_ids = presences |> Enum.map(& &1.person_id) |> Enum.uniq()

    AutoPresenceCandidate
    |> Ash.Query.filter(person_id in ^person_ids)
    |> Ash.read(actor: Actor.system())
  end

  defp with_candidates_whose_window_holds(presences, candidates) do
    candidates_by_person_id = Enum.group_by(candidates, & &1.person_id)
    wall_clocks = presences |> Enum.map(& &1.at) |> CairoWallClock.wall_clocks_at()

    presences
    |> Enum.zip(wall_clocks)
    |> Enum.map(fn {presence, wall_clock} ->
      %{
        presence: presence,
        cairo_date: wall_clock.date,
        candidates:
          candidates_by_person_id
          |> Map.get(presence.person_id, [])
          |> Enum.filter(&window_holds?(&1, wall_clock))
      }
    end)
  end

  defp window_holds?(candidate, %{iso_weekday: iso_weekday, time_of_day: time_of_day}) do
    candidate.iso_weekday == iso_weekday and
      Time.compare(candidate.window_start_time, time_of_day) != :gt and
      Time.compare(time_of_day, candidate.window_end_time) == :lt
  end

  defp warn_unless_matched_exactly_one_meeting(%{presence: presence, candidates: candidates}) do
    case candidates |> Enum.map(& &1.meeting_id) |> Enum.uniq() do
      [] ->
        Logger.warning("Presence matched no meeting window: #{describe(presence)}")

      [_one_meeting] ->
        :ok

      meeting_ids ->
        Logger.warning(
          "Presence matched several meetings: #{describe(presence)} #{Enum.join(meeting_ids, ", ")}"
        )
    end
  end

  defp describe(presence), do: "#{presence.person_id} #{DateTime.to_iso8601(presence.at)}"

  defp write(fingerprint_bot_uid, presences_with_candidates) do
    attendance_groups =
      presences_with_candidates
      |> Enum.flat_map(&attendance_to_record/1)
      |> distinct_attendance_grouped_by_time_earliest_first()

    communions =
      presences_with_candidates
      |> Enum.flat_map(&communion_to_record_if_in_a_communion_window/1)
      |> Enum.uniq()

    if attendance_groups == [] and communions == [] do
      :ok
    else
      fingerprint_bot_uid
      |> write_in_one_transaction(attendance_groups, communions)
      |> ok_or_error()
    end
  end

  defp attendance_to_record(%{presence: presence, candidates: candidates}) do
    for %{window_kind: "attendance"} = candidate <- candidates do
      %{
        meeting_id: candidate.meeting_id,
        person_id: presence.person_id,
        as_servant: candidate.as_servant,
        datetime: presence.at
      }
    end
  end

  defp communion_to_record_if_in_a_communion_window(%{candidates: candidates} = matched) do
    if Enum.any?(candidates, &(&1.window_kind == "communion")),
      do: [%{person_id: matched.presence.person_id, day_id: matched.cairo_date}],
      else: []
  end

  defp distinct_attendance_grouped_by_time_earliest_first(attendance) do
    attendance
    |> Enum.group_by(&DateTime.to_unix(&1.datetime, :microsecond))
    |> Enum.sort_by(fn {time, _records} -> time end)
    |> Enum.map(fn {_time, records} ->
      Enum.uniq_by(records, &{&1.meeting_id, &1.person_id, &1.as_servant})
    end)
  end

  defp write_in_one_transaction(fingerprint_bot_uid, attendance_groups, communions) do
    Ash.DataLayer.transaction(@written_resources, fn ->
      recorded_by_bot = &Map.put(&1, :recorded_by, fingerprint_bot_uid)

      with :ok <-
             bulk_create(
               Enum.map(communions, recorded_by_bot),
               Kodas,
               :record_fingerprint_communion
             ),
           :ok <-
             Enum.reduce_while(attendance_groups, :ok, fn group, :ok ->
               case bulk_create(
                      Enum.map(group, recorded_by_bot),
                      AttendanceRecord,
                      :record_fingerprint_presence
                    ) do
                 :ok -> {:cont, :ok}
                 {:error, error} -> {:halt, {:error, error}}
               end
             end) do
        :ok
      else
        {:error, error} -> Ash.DataLayer.rollback(@written_resources, error)
      end
    end)
  end

  defp bulk_create([], _resource, _action), do: :ok

  defp bulk_create(inputs, resource, action) do
    case Ash.bulk_create(inputs, resource, action,
           actor: Actor.system(),
           return_errors?: true,
           stop_on_error?: true
         ) do
      %Ash.BulkResult{status: :success} -> :ok
      %Ash.BulkResult{errors: errors} -> {:error, Ash.Error.to_error_class(errors)}
    end
  end

  defp ok_or_error({:ok, :ok}), do: :ok
  defp ok_or_error({:error, error}), do: {:error, error}
end
