defmodule ChurchAdmin.Attendance.FingerprintSync.RecordPunchesTest do
  use ChurchAdmin.FingerprintSyncCase, async: false

  import ExUnit.CaptureLog

  alias ChurchAdmin.Attendance.FingerprintSync.{CairoWallClock, RecordPunches}
  alias ChurchAdmin.Repo

  @thursday 4
  @friday 5
  @friday_noon_utc ~U[2026-11-13 12:00:00Z]
  @friday_evening_utc ~U[2026-11-13 16:00:00Z]
  @full_friday [
    iso_weekday: @friday,
    communion: {"07:00", "09:00"},
    attendance: {"09:00", "11:00"}
  ]

  defp sync_punches(punches, now) do
    %{date: date, time_of_day: time_of_day} = CairoWallClock.wall_clock_at(now)

    RecordPunches.record_and_mark_synced(
      %{biotime_server_local_time: "#{date}T#{time_of_day}", punches: punches},
      now
    )
  end

  defp meetings_and_times(person),
    do: person |> attendance_of() |> Enum.map(&{&1.meeting_id, &1.at})

  describe "recording rules" do
    test "records a member's attendance at the punch time, by the fingerprint bot" do
      %{meeting: meeting, service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)

      sync_punches([punch(mina.employee_code, "2026-11-13 09:30:00")], @friday_noon_utc)

      assert attendance_of(mina.person) == [
               %{
                 meeting_id: meeting.id,
                 as_servant: false,
                 at: ~U[2026-11-13 07:30:00Z],
                 recorded_by: fingerprint_bot_uid()
               }
             ]
    end

    test "records communion for the Cairo day, and no attendance, for a punch in the communion window" do
      %{service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)

      sync_punches([punch(mina.employee_code, "2026-11-13 07:30:00")], @friday_noon_utc)

      assert communion_days_of(mina.person) == [~D[2026-11-13]]
      assert attendance_of(mina.person) == []
    end

    test "records the communion by the fingerprint bot in the person's edit history" do
      %{service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)

      sync_punches([punch(mina.employee_code, "2026-11-13 07:30:00")], @friday_noon_utc)
      sync_punches([punch(mina.employee_code, "2026-11-13 08:30:00")], @friday_noon_utc)

      assert edit_recorders_of(mina.person) == [fingerprint_bot_uid()]
    end

    test "records no communion for a punch in the attendance window" do
      %{service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)

      sync_punches([punch(mina.employee_code, "2026-11-13 09:30:00")], @friday_noon_utc)

      assert communion_days_of(mina.person) == []
    end

    test "records both communion and attendance for one punch in each window" do
      %{meeting: meeting, service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)

      sync_punches(
        [
          punch(mina.employee_code, "2026-11-13 08:10:00"),
          punch(mina.employee_code, "2026-11-13 09:05:00")
        ],
        @friday_noon_utc
      )

      assert communion_days_of(mina.person) == [~D[2026-11-13]]
      assert meetings_and_times(mina.person) == [{meeting.id, ~U[2026-11-13 07:05:00Z]}]
    end

    test "counts each punch of one request against its own window's start and end" do
      %{meeting: meeting, service: service} = seed_scheduled_meeting!(@full_friday)
      at_start = seed_member_with_employee_code!(service)
      in_last_second = seed_member_with_employee_code!(service)
      at_end = seed_member_with_employee_code!(service)

      sync_punches(
        [
          punch(at_start.employee_code, "2026-11-13 09:00:00"),
          punch(in_last_second.employee_code, "2026-11-13 10:59:59"),
          punch(at_end.employee_code, "2026-11-13 11:00:00")
        ],
        @friday_noon_utc
      )

      assert meetings_and_times(at_start.person) == [{meeting.id, ~U[2026-11-13 07:00:00Z]}]
      assert communion_days_of(at_start.person) == []

      assert meetings_and_times(in_last_second.person) == [
               {meeting.id, ~U[2026-11-13 08:59:59Z]}
             ]

      assert attendance_of(at_end.person) == []
    end

    test "ignores a punch on another weekday" do
      %{service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)

      sync_punches([punch(mina.employee_code, "2026-11-12 09:30:00")], @friday_noon_utc)

      assert attendance_of(mina.person) == []
      assert communion_days_of(mina.person) == []
    end

    test "records nothing in a meeting that has no schedule" do
      service = seed_service!()
      seed_meeting_without_schedule!(service)
      mina = seed_member_with_employee_code!(service)

      sync_punches([punch(mina.employee_code, "2026-11-13 09:30:00")], @friday_noon_utc)

      assert attendance_of(mina.person) == []
    end

    test "records nothing in an archived meeting" do
      %{service: service} = seed_scheduled_meeting!(@full_friday ++ [archived: true])
      mina = seed_member_with_employee_code!(service)

      sync_punches(
        [
          punch(mina.employee_code, "2026-11-13 08:00:00"),
          punch(mina.employee_code, "2026-11-13 09:30:00")
        ],
        @friday_noon_utc
      )

      assert attendance_of(mina.person) == []
      assert communion_days_of(mina.person) == []
    end

    test "records nothing in a meeting whose roster the person is not on" do
      seed_scheduled_meeting!(@full_friday)
      outsider = seed_member_with_employee_code!(seed_service!())

      sync_punches([punch(outsider.employee_code, "2026-11-13 09:30:00")], @friday_noon_utc)

      assert attendance_of(outsider.person) == []
    end

    test "records the punch in every meeting it matches" do
      first = seed_scheduled_meeting!(@full_friday)

      second =
        seed_scheduled_meeting!(
          [iso_weekday: @friday, attendance: {"09:15", "10:00"}],
          first.service
        )

      mina = seed_member_with_employee_code!(first.service)

      sync_punches([punch(mina.employee_code, "2026-11-13 09:30:00")], @friday_noon_utc)

      assert mina.person |> attendance_of() |> Enum.map(& &1.meeting_id) |> Enum.sort() ==
               Enum.sort([first.meeting.id, second.meeting.id])
    end

    test "does not record a servant where the meeting does not record servants" do
      %{service: service} = seed_scheduled_meeting!(@full_friday ++ [records_servants: false])
      servant = seed_servant_only_on!(service)

      sync_punches([punch(servant.employee_code, "2026-11-13 09:30:00")], @friday_noon_utc)

      assert attendance_of(servant.person) == []
    end

    test "records a servant as a servant where the meeting records servants" do
      %{meeting: meeting, service: service} =
        seed_scheduled_meeting!(@full_friday ++ [records_servants: true])

      servant = seed_servant_only_on!(service)

      sync_punches([punch(servant.employee_code, "2026-11-13 09:30:00")], @friday_noon_utc)

      assert servant.person |> attendance_of() |> Enum.map(&{&1.meeting_id, &1.as_servant}) == [
               {meeting.id, true}
             ]
    end

    test "records a servant's communion even where the meeting does not record servants" do
      %{service: service} = seed_scheduled_meeting!(@full_friday ++ [records_servants: false])
      servant = seed_servant_only_on!(service)

      sync_punches([punch(servant.employee_code, "2026-11-13 08:00:00")], @friday_noon_utc)

      assert communion_days_of(servant.person) == [~D[2026-11-13]]
    end

    test "records a person who is both a member and a servant of the meeting in both roles" do
      %{service: service} = seed_scheduled_meeting!(@full_friday ++ [records_servants: true])
      mina = seed_member_with_employee_code!(service)
      make_servant_of!(service, mina.person)

      sync_punches([punch(mina.employee_code, "2026-11-13 09:30:00")], @friday_noon_utc)

      assert mina.person |> attendance_of() |> Enum.map(& &1.as_servant) == [false, true]
    end

    test "skips an unlinked employee code and still records the rest of the batch" do
      %{service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)

      sync_punches(
        [
          punch("code-nobody-holds", "2026-11-13 09:30:00"),
          punch(mina.employee_code, "2026-11-13 09:31:00")
        ],
        @friday_noon_utc
      )

      assert length(attendance_of(mina.person)) == 1
    end

    test "records nothing for a soft-deleted person" do
      %{service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)
      soft_delete_person!(mina.person)

      sync_punches(
        [
          punch(mina.employee_code, "2026-11-13 08:00:00"),
          punch(mina.employee_code, "2026-11-13 09:30:00")
        ],
        @friday_noon_utc
      )

      assert attendance_of(mina.person) == []
      assert communion_days_of(mina.person) == []
    end

    test "skips a punch whose time carries a zone offset and still records the rest of the batch" do
      %{service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)

      sync_punches(
        [
          punch(mina.employee_code, "2026-11-13T09:10:00+02:00"),
          punch(mina.employee_code, "2026-11-13 09:31:00")
        ],
        @friday_noon_utc
      )

      assert mina.person |> attendance_of() |> Enum.map(& &1.at) == [~U[2026-11-13 07:31:00Z]]
    end

    test "accepts the same punch twice in one request" do
      %{service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)
      same_punch = punch(mina.employee_code, "2026-11-13 09:30:00")

      sync_punches([same_punch, same_punch], @friday_noon_utc)

      assert length(attendance_of(mina.person)) == 1
    end

    test "records each person only in their own meeting when one request carries two people" do
      meeting_of_amira =
        seed_scheduled_meeting!(iso_weekday: @friday, attendance: {"09:00", "11:00"})

      meeting_of_bishoy =
        seed_scheduled_meeting!(iso_weekday: @friday, attendance: {"09:00", "11:00"})

      amira = seed_member_with_employee_code!(meeting_of_amira.service)
      bishoy = seed_member_with_employee_code!(meeting_of_bishoy.service)
      servant = seed_human_user!()

      record_attendance_by_hand!(
        meeting_of_bishoy.meeting,
        bishoy.person,
        ~U[2026-11-13 07:05:00Z],
        servant
      )

      sync_punches(
        [
          punch(amira.employee_code, "2026-11-13 09:10:00"),
          punch(bishoy.employee_code, "2026-11-13 10:40:00")
        ],
        @friday_noon_utc
      )

      assert attendance_of(amira.person) == [
               %{
                 meeting_id: meeting_of_amira.meeting.id,
                 as_servant: false,
                 at: ~U[2026-11-13 07:10:00Z],
                 recorded_by: fingerprint_bot_uid()
               }
             ]

      assert attendance_of(bishoy.person) == [
               %{
                 meeting_id: meeting_of_bishoy.meeting.id,
                 as_servant: false,
                 at: ~U[2026-11-13 07:05:00Z],
                 recorded_by: servant.uid
               }
             ]
    end

    test "records each person only in the meeting whose window holds their own punch when both are on both rosters" do
      morning = seed_scheduled_meeting!(iso_weekday: @friday, attendance: {"09:00", "11:00"})

      evening =
        seed_scheduled_meeting!(
          [iso_weekday: @friday, attendance: {"17:00", "19:00"}],
          morning.service
        )

      amira = seed_member_with_employee_code!(morning.service)
      bishoy = seed_member_with_employee_code!(morning.service)

      sync_punches(
        [
          punch(amira.employee_code, "2026-11-13 09:30:00"),
          punch(bishoy.employee_code, "2026-11-13 17:30:00")
        ],
        @friday_evening_utc
      )

      assert meetings_and_times(amira.person) == [{morning.meeting.id, ~U[2026-11-13 07:30:00Z]}]
      assert meetings_and_times(bishoy.person) == [{evening.meeting.id, ~U[2026-11-13 15:30:00Z]}]
    end

    test "records each of one person's two punches only in the meeting whose window holds it" do
      morning = seed_scheduled_meeting!(iso_weekday: @friday, attendance: {"09:00", "11:00"})

      evening =
        seed_scheduled_meeting!(
          [iso_weekday: @friday, attendance: {"17:00", "19:00"}],
          morning.service
        )

      mina = seed_member_with_employee_code!(morning.service)

      sync_punches(
        [
          punch(mina.employee_code, "2026-11-13 09:30:00"),
          punch(mina.employee_code, "2026-11-13 17:30:00")
        ],
        @friday_evening_utc
      )

      assert mina.person |> meetings_and_times() |> Map.new() == %{
               morning.meeting.id => ~U[2026-11-13 07:30:00Z],
               evening.meeting.id => ~U[2026-11-13 15:30:00Z]
             }
    end

    test "fails without recording when there is no fingerprint bot user" do
      %{service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)

      Repo.query!(
        "update auth.users_data set user_type = 'human' where user_type = 'fingerprint_bot'"
      )

      assert {:error, _reason} =
               sync_punches([punch(mina.employee_code, "2026-11-13 09:30:00")], @friday_noon_utc)

      assert attendance_of(mina.person) == []
    end
  end

  describe "earliest time and last writer" do
    test "keeps the earlier punch when a later one arrives in a later request" do
      %{service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)

      sync_punches([punch(mina.employee_code, "2026-11-13 09:10:00")], @friday_noon_utc)
      sync_punches([punch(mina.employee_code, "2026-11-13 10:40:00")], @friday_noon_utc)

      assert mina.person |> attendance_of() |> Enum.map(& &1.at) == [~U[2026-11-13 07:10:00Z]]
    end

    test "keeps the earliest of several punches sent latest first in one request" do
      %{service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)

      sync_punches(
        [
          punch(mina.employee_code, "2026-11-13 10:40:00"),
          punch(mina.employee_code, "2026-11-13 09:10:00")
        ],
        @friday_noon_utc
      )

      assert mina.person |> attendance_of() |> Enum.map(& &1.at) == [~U[2026-11-13 07:10:00Z]]
    end

    test "moves the time back to an earlier punch that arrives late" do
      %{service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)

      sync_punches([punch(mina.employee_code, "2026-11-13 10:40:00")], @friday_noon_utc)
      sync_punches([punch(mina.employee_code, "2026-11-13 09:10:00")], @friday_noon_utc)

      assert mina.person |> attendance_of() |> Enum.map(& &1.at) == [~U[2026-11-13 07:10:00Z]]
    end

    test "leaves a servant's earlier manual record and its recorder untouched" do
      %{meeting: meeting, service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)
      servant = seed_human_user!()
      record_attendance_by_hand!(meeting, mina.person, ~U[2026-11-13 07:05:00Z], servant)

      sync_punches([punch(mina.employee_code, "2026-11-13 09:30:00")], @friday_noon_utc)

      assert mina.person |> attendance_of() |> Enum.map(&{&1.at, &1.recorded_by}) == [
               {~U[2026-11-13 07:05:00Z], servant.uid}
             ]
    end

    test "replaces a servant's later manual record with the earlier punch, recorded by the bot" do
      %{meeting: meeting, service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)

      record_attendance_by_hand!(
        meeting,
        mina.person,
        ~U[2026-11-13 08:50:00Z],
        seed_human_user!()
      )

      sync_punches([punch(mina.employee_code, "2026-11-13 09:30:00")], @friday_noon_utc)

      assert mina.person |> attendance_of() |> Enum.map(&{&1.at, &1.recorded_by}) == [
               {~U[2026-11-13 07:30:00Z], fingerprint_bot_uid()}
             ]
    end

    test "keeps one communion record when a second punch falls in the communion window" do
      %{service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)

      sync_punches([punch(mina.employee_code, "2026-11-13 07:10:00")], @friday_noon_utc)
      sync_punches([punch(mina.employee_code, "2026-11-13 08:10:00")], @friday_noon_utc)

      assert communion_days_of(mina.person) == [~D[2026-11-13]]
    end

    test "records new attendance in a batch that also resends an already recorded communion" do
      %{meeting: meeting, service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)
      communion_punch = punch(mina.employee_code, "2026-11-13 07:10:00")

      {:ok, _report} = sync_punches([communion_punch], @friday_noon_utc)

      assert {:ok, %{matched_a_window: 2}} =
               sync_punches(
                 [communion_punch, punch(mina.employee_code, "2026-11-13 09:30:00")],
                 @friday_noon_utc
               )

      assert communion_days_of(mina.person) == [~D[2026-11-13]]
      assert meetings_and_times(mina.person) == [{meeting.id, ~U[2026-11-13 07:30:00Z]}]
      assert edit_recorders_of(mina.person) == [fingerprint_bot_uid()]
    end

    test "changes nothing when a recorded batch is sent again" do
      %{service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)

      batch = [
        punch(mina.employee_code, "2026-11-13 07:10:00"),
        punch(mina.employee_code, "2026-11-13 09:30:00")
      ]

      {:ok, report} = sync_punches(batch, @friday_noon_utc)
      recorded = attendance_of(mina.person)

      assert sync_punches(batch, @friday_noon_utc) == {:ok, report}
      assert attendance_of(mina.person) == recorded
      assert communion_days_of(mina.person) == [~D[2026-11-13]]
      assert edit_recorders_of(mina.person) == [fingerprint_bot_uid()]
    end
  end

  describe "time limits" do
    setup do
      %{service: service} =
        seed_scheduled_meeting!(iso_weekday: @friday, attendance: {"00:00", "23:59:59"})

      {:ok, mina: seed_member_with_employee_code!(service)}
    end

    test "skips a punch further in the future than the clock tolerance", %{mina: mina} do
      sync_punches([punch(mina.employee_code, "2026-11-13 14:06:00")], @friday_noon_utc)

      assert attendance_of(mina.person) == []
    end

    test "accepts a punch in the future within the clock tolerance", %{mina: mina} do
      sync_punches([punch(mina.employee_code, "2026-11-13 14:04:00")], @friday_noon_utc)

      assert length(attendance_of(mina.person)) == 1
    end

    test "skips a punch older than ten days", %{mina: mina} do
      sync_punches([punch(mina.employee_code, "2026-11-13 14:00:00")], ~U[2026-11-23 12:00:01Z])

      assert attendance_of(mina.person) == []
    end

    test "accepts a punch exactly ten days old", %{mina: mina} do
      sync_punches([punch(mina.employee_code, "2026-11-13 14:00:00")], ~U[2026-11-23 12:00:00Z])

      assert length(attendance_of(mina.person)) == 1
    end
  end

  describe "report" do
    test "counts each punch of a batch under what became of it" do
      %{service: service} =
        seed_scheduled_meeting!(iso_weekday: @friday, attendance: {"09:00", "11:00"})

      mina = seed_member_with_employee_code!(service)

      report =
        RecordPunches.record_and_mark_synced(
          %{
            biotime_server_local_time: "2026-11-13T14:00:00",
            punches: [
              punch(mina.employee_code, "2026-11-13 09:30:00"),
              punch(mina.employee_code, "2026-11-13 09:40:00"),
              punch(mina.employee_code, "2026-11-13 12:30:00"),
              punch(mina.employee_code, "2026-11-13T09:30:00+02:00"),
              %{"employeeCode" => mina.employee_code},
              punch(mina.employee_code, "2026-11-03 13:59:59"),
              punch(mina.employee_code, "2026-11-13 14:05:01"),
              punch("code-nobody-holds", "2026-11-13 09:30:00")
            ]
          },
          @friday_noon_utc
        )

      assert report ==
               {:ok,
                %{
                  matched_a_window: 2,
                  matched_no_window: 1,
                  ignored_malformed: 2,
                  ignored_too_old: 1,
                  ignored_in_future: 1,
                  ignored_unlinked_employee_code: 1
                }}
    end

    test "counts a soft-deleted person's punch as an unlinked employee code" do
      %{service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)
      soft_delete_person!(mina.person)

      assert {:ok, %{ignored_unlinked_employee_code: 1, matched_no_window: 0}} =
               sync_punches([punch(mina.employee_code, "2026-11-13 09:30:00")], @friday_noon_utc)
    end

    test "trims the employee code before looking it up" do
      %{service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)

      sync_punches([punch(" #{mina.employee_code} ", "2026-11-13 09:30:00")], @friday_noon_utc)

      assert length(attendance_of(mina.person)) == 1
    end
  end

  describe "daylight saving" do
    defp recorded_times_of_punch_at(punched_at_cairo_time, schedule, now) do
      %{service: service} = seed_scheduled_meeting!(schedule)
      mina = seed_member_with_employee_code!(service)

      sync_punches([punch(mina.employee_code, punched_at_cairo_time)], now)

      mina.person |> attendance_of() |> Enum.map(& &1.at)
    end

    test "records a punch in the hour repeated when clocks go back at its first pass" do
      assert recorded_times_of_punch_at(
               "2026-10-29 23:30:00",
               [iso_weekday: @thursday, attendance: {"23:00", "23:59"}],
               ~U[2026-10-29 22:00:00Z]
             ) == [~U[2026-10-29 20:30:00Z]]
    end

    test "records a punch in the hour skipped when clocks go forward an hour later, on the new day" do
      assert recorded_times_of_punch_at(
               "2026-04-24 00:30:00",
               [iso_weekday: @friday, attendance: {"01:00", "02:00"}],
               ~U[2026-04-23 22:31:00Z]
             ) == [~U[2026-04-23 22:30:00Z]]
    end

    test "records a punch just after the hour skipped when clocks go forward on the new day" do
      assert recorded_times_of_punch_at(
               "2026-04-24 01:10:00",
               [iso_weekday: @friday, attendance: {"01:00", "02:00"}],
               ~U[2026-04-23 22:11:00Z]
             ) == [~U[2026-04-23 22:10:00Z]]
    end

    test "records the Cairo date, not the UTC date, as the communion day of a punch after Cairo midnight" do
      %{service: service} =
        seed_scheduled_meeting!(
          iso_weekday: @friday,
          communion: {"00:00", "02:00"},
          attendance: {"02:00", "03:00"}
        )

      mina = seed_member_with_employee_code!(service)

      sync_punches(
        [
          punch(mina.employee_code, "2026-11-13 00:30:00"),
          punch(mina.employee_code, "2026-11-13 02:30:00")
        ],
        ~U[2026-11-13 01:00:00Z]
      )

      assert communion_days_of(mina.person) == [~D[2026-11-13]]
      assert length(attendance_of(mina.person)) == 1
    end
  end

  describe "warnings" do
    @biotime_clock_matching_cairo "2026-11-13T14:00:00"

    defp warning_count_while_syncing(punches, biotime_server_local_time) do
      log =
        capture_log([level: :warning], fn ->
          RecordPunches.record_and_mark_synced(
            %{biotime_server_local_time: biotime_server_local_time, punches: punches},
            @friday_noon_utc
          )
        end)

      ~r/\[warning\]/ |> Regex.scan(log) |> length()
    end

    test "logs nothing for a punch recorded in one meeting" do
      %{service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)

      assert warning_count_while_syncing(
               [punch(mina.employee_code, "2026-11-13 09:30:00")],
               @biotime_clock_matching_cairo
             ) == 0
    end

    test "warns about a punch that matches no window" do
      %{service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)

      assert warning_count_while_syncing(
               [punch(mina.employee_code, "2026-11-13 12:30:00")],
               @biotime_clock_matching_cairo
             ) == 1
    end

    test "warns about a punch recorded in several meetings" do
      first = seed_scheduled_meeting!(@full_friday)

      seed_scheduled_meeting!(
        [iso_weekday: @friday, attendance: {"09:15", "10:00"}],
        first.service
      )

      mina = seed_member_with_employee_code!(first.service)

      assert warning_count_while_syncing(
               [punch(mina.employee_code, "2026-11-13 09:30:00")],
               @biotime_clock_matching_cairo
             ) == 1
    end

    test "warns once for each copy of the same punch that matches no window" do
      %{service: service} = seed_scheduled_meeting!(@full_friday)
      mina = seed_member_with_employee_code!(service)
      same_punch = punch(mina.employee_code, "2026-11-13 12:30:00")

      assert warning_count_while_syncing([same_punch, same_punch], @biotime_clock_matching_cairo) ==
               2
    end

    test "warns once for each copy of the same punch recorded in several meetings" do
      first = seed_scheduled_meeting!(@full_friday)

      seed_scheduled_meeting!(
        [iso_weekday: @friday, attendance: {"09:15", "10:00"}],
        first.service
      )

      mina = seed_member_with_employee_code!(first.service)
      same_punch = punch(mina.employee_code, "2026-11-13 09:30:00")

      assert warning_count_while_syncing([same_punch, same_punch], @biotime_clock_matching_cairo) ==
               2
    end

    test "warns about a punch from the future" do
      %{service: service} =
        seed_scheduled_meeting!(iso_weekday: @friday, attendance: {"14:00", "15:00"})

      mina = seed_member_with_employee_code!(service)

      assert warning_count_while_syncing(
               [punch(mina.employee_code, "2026-11-13 14:06:00")],
               @biotime_clock_matching_cairo
             ) == 1
    end

    test "warns about an unlinked employee code" do
      assert warning_count_while_syncing(
               [punch("code-nobody-holds", "2026-11-13 09:30:00")],
               @biotime_clock_matching_cairo
             ) == 1
    end

    test "warns when the BioTime server clock is an hour ahead of or behind Cairo time" do
      assert warning_count_while_syncing([], "2026-11-13T15:00:00") == 1
      assert warning_count_while_syncing([], "2026-11-13T13:00:00") == 1
    end

    test "warns when the BioTime server time carries a zone, so it cannot be compared" do
      assert warning_count_while_syncing([], "2026-11-13T14:00:00Z") == 1
    end

    test "logs nothing when the BioTime server clock is four minutes off Cairo time" do
      assert warning_count_while_syncing([], "2026-11-13T14:04:00") == 0
    end
  end

  describe "sync status" do
    test "sets the last sync time on a call that carries no punches" do
      sync_punches([], ~U[2026-11-14 05:00:00Z])

      assert last_synced_at() == ~U[2026-11-14 05:00:00Z]
    end

    test "moves the last sync time on a later call" do
      sync_punches([], ~U[2026-11-14 05:00:00Z])
      sync_punches([], ~U[2026-11-14 05:00:15Z])

      assert last_synced_at() == ~U[2026-11-14 05:00:15Z]
    end

    test "keeps the later sync time, logging no failure, when an earlier call finishes after it" do
      sync_punches([], ~U[2026-11-14 05:00:15Z])

      errors_logged =
        capture_log([level: :error], fn -> sync_punches([], ~U[2026-11-14 05:00:00Z]) end)

      assert last_synced_at() == ~U[2026-11-14 05:00:15Z]
      assert errors_logged == ""
    end

    test "marks the sync time when no punch of the batch is linked" do
      sync_punches([punch("code-nobody-holds", "2026-11-13 09:30:00")], @friday_noon_utc)

      assert last_synced_at() == @friday_noon_utc
    end
  end

  defp edit_recorders_of(person) do
    %{rows: rows} =
      Repo.query!(
        "select recorded_by::text from history.edit_history where \"table\" = 'persons' and record_id = $1",
        [Ecto.UUID.dump!(person.id)]
      )

    List.flatten(rows)
  end
end
