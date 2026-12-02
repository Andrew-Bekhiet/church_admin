defmodule ChurchAdmin.Attendance.FingerprintSync.CairoWallClock do
  @moduledoc """
  Converts between instants and Cairo wall clocks with the database's time
  zone data, the same data that buckets attendance into Cairo days.
  """

  alias ChurchAdmin.Repo

  @type wall_clock :: %{iso_weekday: 1..7, date: Date.t(), time_of_day: Time.t()}

  @spec wall_clock_at(DateTime.t()) :: wall_clock()
  def wall_clock_at(instant), do: instant |> List.wrap() |> wall_clocks_at() |> hd()

  @spec wall_clocks_at([DateTime.t()]) :: [wall_clock()]
  def wall_clocks_at([]), do: []

  def wall_clocks_at(instants) do
    %{rows: rows} =
      Repo.query!(
        """
        select extract(isodow from cairo.wall_clock)::integer, cairo.wall_clock::date, cairo.wall_clock::time
        from unnest($1::timestamptz[]) with ordinality as given(instant, position)
        cross join lateral (select given.instant at time zone 'Africa/Cairo' as wall_clock) as cairo
        order by given.position
        """,
        [instants]
      )

    for [iso_weekday, date, time_of_day] <- rows do
      %{iso_weekday: iso_weekday, date: date, time_of_day: Time.truncate(time_of_day, :second)}
    end
  end

  @doc """
  The earliest instant each Cairo wall clock shows: the first pass of the hour
  repeated when clocks go back, and the pre-change offset for a time in the
  hour skipped when they go forward.
  """
  @spec earliest_instants_at([NaiveDateTime.t()]) :: [DateTime.t()]
  def earliest_instants_at([]), do: []

  def earliest_instants_at(wall_clocks) do
    %{rows: rows} =
      Repo.query!(
        """
        select case
          when (reading.later_pass - interval '1 hour') at time zone 'Africa/Cairo' = given.wall_clock
            then reading.later_pass - interval '1 hour'
          else reading.later_pass
        end
        from unnest($1::timestamp[]) with ordinality as given(wall_clock, position)
        cross join lateral (select given.wall_clock at time zone 'Africa/Cairo' as later_pass) as reading
        order by given.position
        """,
        [wall_clocks]
      )

    for [instant] <- rows, do: DateTime.truncate(instant, :second)
  end
end
