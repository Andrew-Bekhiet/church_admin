defmodule ChurchAdmin.Attendance.FingerprintSync.BiotimeClockDrift do
  @moduledoc """
  How far the BioTime server's zoneless local clock is from Cairo's wall
  clock, in seconds. Only a warning hangs on it: punches are read as Cairo
  time whatever the drift.
  """

  alias ChurchAdmin.Attendance.FingerprintSync.CairoWallClock

  @tolerated_drift_seconds 5 * 60
  @zoneless_local_time ~r/\A\d{4}-\d{2}-\d{2}T\d{2}:\d{2}(:\d{2}(\.\d+)?)?\z/

  @type drift :: {:ok, integer()} | :unreadable

  @spec drift_from_cairo_wall_clock(String.t(), DateTime.t()) :: drift()
  def drift_from_cairo_wall_clock(zoneless_local_time, now) do
    with true <- Regex.match?(@zoneless_local_time, zoneless_local_time),
         {:ok, server_wall_clock} <- NaiveDateTime.from_iso8601(zoneless_local_time) do
      %{date: date, time_of_day: time_of_day} = CairoWallClock.wall_clock_at(now)
      cairo_wall_clock = NaiveDateTime.new!(date, time_of_day)

      {:ok, NaiveDateTime.diff(server_wall_clock, cairo_wall_clock, :second)}
    else
      _unreadable -> :unreadable
    end
  end

  @spec known_to_be_within_tolerated_drift?(drift()) :: boolean()
  def known_to_be_within_tolerated_drift?({:ok, seconds}),
    do: abs(seconds) <= @tolerated_drift_seconds

  def known_to_be_within_tolerated_drift?(:unreadable), do: false
end
