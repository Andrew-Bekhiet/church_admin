defmodule ChurchAdmin.Attendance.FingerprintSync.CairoWallClockTest do
  use ChurchAdmin.DataCase, async: true

  alias ChurchAdmin.Attendance.FingerprintSync.CairoWallClock

  describe "wall_clock_at/1" do
    test "reads winter time two hours ahead of UTC" do
      assert CairoWallClock.wall_clock_at(~U[2026-11-13 07:00:00Z]) == %{
               iso_weekday: 5,
               date: ~D[2026-11-13],
               time_of_day: ~T[09:00:00]
             }
    end

    test "reads the Fridays either side of both clock changes at their own offsets" do
      times_of_day =
        for instant <- [
              ~U[2026-04-17 08:30:00Z],
              ~U[2026-04-24 08:30:00Z],
              ~U[2026-10-23 08:30:00Z],
              ~U[2026-10-30 08:30:00Z]
            ],
            do: CairoWallClock.wall_clock_at(instant).time_of_day

      assert times_of_day == [~T[10:30:00], ~T[11:30:00], ~T[11:30:00], ~T[10:30:00]]
    end

    test "jumps over the hour skipped when clocks go forward" do
      assert CairoWallClock.wall_clocks_at([~U[2026-04-23 21:59:59Z], ~U[2026-04-23 22:00:00Z]]) ==
               [
                 %{iso_weekday: 4, date: ~D[2026-04-23], time_of_day: ~T[23:59:59]},
                 %{iso_weekday: 5, date: ~D[2026-04-24], time_of_day: ~T[01:00:00]}
               ]
    end

    test "reads both passes of the hour repeated when clocks go back as Thursday" do
      assert CairoWallClock.wall_clocks_at([~U[2026-10-29 20:30:00Z], ~U[2026-10-29 21:30:00Z]]) ==
               [
                 %{iso_weekday: 4, date: ~D[2026-10-29], time_of_day: ~T[23:30:00]},
                 %{iso_weekday: 4, date: ~D[2026-10-29], time_of_day: ~T[23:30:00]}
               ]
    end

    test "counts Sunday as the seventh weekday" do
      assert CairoWallClock.wall_clock_at(~U[2026-11-15 10:00:00Z]).iso_weekday == 7
    end
  end

  describe "earliest_instants_at/1" do
    test "reads winter and summer wall clocks at their own offsets" do
      assert CairoWallClock.earliest_instants_at([
               ~N[2026-11-13 09:30:00],
               ~N[2026-07-10 09:30:00]
             ]) == [~U[2026-11-13 07:30:00Z], ~U[2026-07-10 06:30:00Z]]
    end

    test "reads a time in the hour repeated when clocks go back as its first pass" do
      assert CairoWallClock.earliest_instants_at([~N[2026-10-29 23:30:00]]) ==
               [~U[2026-10-29 20:30:00Z]]
    end

    test "reads the second before the repeated hour as summer time and the hour after it as winter time" do
      assert CairoWallClock.earliest_instants_at([
               ~N[2026-10-29 22:59:59],
               ~N[2026-10-30 00:00:00]
             ]) == [~U[2026-10-29 19:59:59Z], ~U[2026-10-29 22:00:00Z]]
    end

    test "moves a time in the hour skipped when clocks go forward an hour later" do
      assert CairoWallClock.earliest_instants_at([
               ~N[2026-04-24 00:30:00],
               ~N[2026-04-24 01:30:00]
             ]) == [~U[2026-04-23 22:30:00Z], ~U[2026-04-23 22:30:00Z]]
    end

    test "reads nothing from no wall clocks" do
      assert CairoWallClock.earliest_instants_at([]) == []
    end
  end
end
