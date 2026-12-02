defmodule ChurchAdmin.Attendance.FingerprintSync.BiotimeClockDriftTest do
  use ChurchAdmin.DataCase, async: true

  alias ChurchAdmin.Attendance.FingerprintSync.BiotimeClockDrift

  @now ~U[2026-11-13 07:00:00Z]
  @hour_in_seconds 60 * 60

  describe "drift_from_cairo_wall_clock/2" do
    test "is zero for a server clock showing Cairo time" do
      assert BiotimeClockDrift.drift_from_cairo_wall_clock("2026-11-13T09:00:00", @now) ==
               {:ok, 0}
    end

    test "is one hour for a server clock that missed the change back from summer time" do
      assert BiotimeClockDrift.drift_from_cairo_wall_clock("2026-11-13T10:00:00", @now) ==
               {:ok, @hour_in_seconds}
    end

    test "is minus one hour for a server clock an hour behind Cairo time" do
      assert BiotimeClockDrift.drift_from_cairo_wall_clock("2026-11-13T08:00:00", @now) ==
               {:ok, -@hour_in_seconds}
    end

    test "is zero in both passes of the hour repeated when clocks go back" do
      drifts =
        for now <- [~U[2026-10-29 20:30:00Z], ~U[2026-10-29 21:30:00Z]],
            do: BiotimeClockDrift.drift_from_cairo_wall_clock("2026-10-29T23:30:00", now)

      assert drifts == [{:ok, 0}, {:ok, 0}]
    end

    test "is minus one hour for a server clock showing a time in the hour Cairo skipped" do
      assert BiotimeClockDrift.drift_from_cairo_wall_clock(
               "2026-04-24T00:30:00",
               ~U[2026-04-23 22:30:00Z]
             ) == {:ok, -@hour_in_seconds}
    end

    test "is unreadable for a server time that carries a zone" do
      drifts =
        for time <- ["2026-11-13T09:00:00Z", "2026-11-13T09:00:00+02:00"],
            do: BiotimeClockDrift.drift_from_cairo_wall_clock(time, @now)

      assert drifts == [:unreadable, :unreadable]
    end

    test "is unreadable for a server time that is not a time" do
      assert BiotimeClockDrift.drift_from_cairo_wall_clock("nine o'clock", @now) == :unreadable
    end
  end

  describe "known_to_be_within_tolerated_drift?/1" do
    test "tolerates five minutes either way and nothing beyond or unreadable" do
      verdicts =
        Enum.map(
          [{:ok, -300}, {:ok, 300}, {:ok, 240}, {:ok, -301}, {:ok, 301}, :unreadable],
          &BiotimeClockDrift.known_to_be_within_tolerated_drift?/1
        )

      assert verdicts == [true, true, true, false, false, false]
    end
  end
end
