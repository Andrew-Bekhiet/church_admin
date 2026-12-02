defmodule ChurchAdminWeb.FingerprintPunchesControllerTest do
  use ChurchAdminWeb.ConnCase, async: false

  import ChurchAdmin.FingerprintSyncCase,
    only: [
      attendance_of: 1,
      last_synced_at: 0,
      seed_member_with_employee_code!: 1,
      seed_scheduled_meeting!: 1
    ]

  alias ChurchAdmin.Attendance.FingerprintSync.CairoWallClock
  alias ChurchAdmin.Repo

  @configured_secret "the-configured-fingerprint-sync-secret"
  @empty_report %{
    "matchedAWindow" => 0,
    "matchedNoWindow" => 0,
    "ignoredMalformed" => 0,
    "ignoredTooOld" => 0,
    "ignoredInFuture" => 0,
    "ignoredUnlinkedEmployeeCode" => 0
  }
  @empty_batch %{"biotimeServerLocalTime" => "2026-11-13T14:00:00", "punches" => []}

  setup do
    previous = Application.get_env(:church_admin, :fingerprint_sync_secret)
    Application.put_env(:church_admin, :fingerprint_sync_secret, @configured_secret)
    on_exit(fn -> Application.put_env(:church_admin, :fingerprint_sync_secret, previous) end)
  end

  defp post_batch(body, secret_header) do
    secret_headers =
      if secret_header, do: [{"x-fingerprint-sync-secret", secret_header}], else: []

    [{"content-type", "application/json"} | secret_headers]
    |> Enum.reduce(build_conn(), fn {name, value}, conn -> put_req_header(conn, name, value) end)
    |> post("/api/fingerprint/punches", Jason.encode!(body))
  end

  defp cairo_wall_clock_now do
    %{date: date, time_of_day: time_of_day} = CairoWallClock.wall_clock_at(DateTime.utc_now())
    %{date: date, time_of_day: time_of_day}
  end

  defp yesterday_noon_in_cairo(cairo) do
    yesterday = Date.add(cairo.date, -1)

    %{
      punched_at: "#{yesterday} 12:00:00",
      schedule: [iso_weekday: Date.day_of_week(yesterday), attendance: {"11:00", "13:00"}]
    }
  end

  defp punch(employee_code, punched_at_cairo_time) do
    %{
      "employeeCode" => employee_code,
      "punchedAtCairoTime" => punched_at_cairo_time,
      "terminalSerial" => "t"
    }
  end

  test "answers 200 with what it did with the punch, records it and marks the sync time" do
    cairo = cairo_wall_clock_now()
    yesterday_noon = yesterday_noon_in_cairo(cairo)
    %{meeting: meeting, service: service} = seed_scheduled_meeting!(yesterday_noon.schedule)
    mina = seed_member_with_employee_code!(service)
    sent_from = DateTime.truncate(DateTime.utc_now(), :second)

    conn =
      post_batch(
        %{
          "biotimeServerLocalTime" => "#{cairo.date}T#{cairo.time_of_day}",
          "punches" => [punch(mina.employee_code, yesterday_noon.punched_at)]
        },
        @configured_secret
      )

    answered_by = DateTime.utc_now()

    assert json_response(conn, 200) == %{@empty_report | "matchedAWindow" => 1}
    assert mina.person |> attendance_of() |> Enum.map(& &1.meeting_id) == [meeting.id]
    assert DateTime.compare(last_synced_at(), sent_from) != :lt
    assert DateTime.compare(last_synced_at(), answered_by) != :gt
  end

  test "answers 401 to a wrong or missing secret" do
    assert post_batch(@empty_batch, "a-wrong-secret").status == 401
    assert post_batch(@empty_batch, nil).status == 401
  end

  test "answers 401 when no secret is configured, even to an empty secret header" do
    for unconfigured <- [nil, ""] do
      Application.put_env(:church_admin, :fingerprint_sync_secret, unconfigured)

      assert post_batch(@empty_batch, "").status == 401
    end
  end

  test "answers 200 and counts a malformed punch in a batch" do
    conn =
      post_batch(%{@empty_batch | "punches" => [%{"employeeCode" => "1042"}]}, @configured_secret)

    assert json_response(conn, 200) == %{@empty_report | "ignoredMalformed" => 1}
  end

  test "answers 200 with nothing counted to an empty batch" do
    assert json_response(post_batch(@empty_batch, @configured_secret), 200) == @empty_report
  end

  test "accepts as many punches as the poller sends in one request" do
    conn = post_batch(%{@empty_batch | "punches" => List.duplicate(%{}, 500)}, @configured_secret)

    assert json_response(conn, 200) == %{@empty_report | "ignoredMalformed" => 500}
  end

  test "answers 400 to more punches than one request may carry" do
    punches = "1042" |> punch("2026-11-13 09:30:00") |> List.duplicate(501)

    assert post_batch(%{@empty_batch | "punches" => punches}, @configured_secret).status == 400
  end

  test "answers 400 to a body that is not a batch" do
    assert post_batch([], @configured_secret).status == 400
    assert post_batch(%{}, @configured_secret).status == 400
  end

  test "answers 400 to a batch without the BioTime server time, with an offset, or in UTC without seconds" do
    assert post_batch(%{"punches" => []}, @configured_secret).status == 400

    with_offset = %{@empty_batch | "biotimeServerLocalTime" => "2026-11-13T14:00:00+02:00"}
    assert post_batch(with_offset, @configured_secret).status == 400

    utc_without_seconds = %{@empty_batch | "biotimeServerLocalTime" => "2026-11-13T14:00Z"}
    assert post_batch(utc_without_seconds, @configured_secret).status == 400
  end

  test "accepts a BioTime server time in UTC or without seconds" do
    for local_time <- ["2026-11-13T14:00:00Z", "2026-11-13T14:00", "2026-11-13T14:00:00.123"] do
      conn =
        post_batch(%{@empty_batch | "biotimeServerLocalTime" => local_time}, @configured_secret)

      assert conn.status == 200, local_time
    end
  end

  test "answers 500 when the punches cannot be recorded" do
    cairo = cairo_wall_clock_now()
    yesterday_noon = yesterday_noon_in_cairo(cairo)
    %{service: service} = seed_scheduled_meeting!(yesterday_noon.schedule)
    mina = seed_member_with_employee_code!(service)

    Repo.query!(
      "update auth.users_data set user_type = 'human' where user_type = 'fingerprint_bot'"
    )

    conn =
      post_batch(
        %{
          "biotimeServerLocalTime" => "#{cairo.date}T#{cairo.time_of_day}",
          "punches" => [punch(mina.employee_code, yesterday_noon.punched_at)]
        },
        @configured_secret
      )

    assert conn.status == 500
    assert attendance_of(mina.person) == []
  end
end
