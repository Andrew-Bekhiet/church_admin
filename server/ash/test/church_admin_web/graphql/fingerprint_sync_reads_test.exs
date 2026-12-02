defmodule ChurchAdminWeb.Graphql.FingerprintSyncReadsTest do
  use ChurchAdminWeb.ConnCase, async: false

  alias ChurchAdmin.{Factory, FirebaseTokens, Repo}

  defp run(conn, user, document) do
    claims = user |> Factory.firebase_account!() |> FirebaseTokens.valid_claims()

    conn
    |> put_req_header("authorization", "Bearer " <> FirebaseTokens.unsigned(claims))
    |> post("/gql", %{"query" => document})
    |> json_response(200)
  end

  defp user_holding!(permissions) do
    user = Factory.user!()
    Factory.permissions!(user, permissions)
    user
  end

  @last_synced_at "{ fingerprintSyncStatuses { results { lastSyncedAt } } }"

  test "an approved user reads when the fingerprint sync last reached the server" do
    Repo.query!(
      "insert into operations.fingerprint_sync_status (last_synced_at) values ('2026-11-13 07:30:00Z')"
    )

    response = run(build_conn(), user_holding!(["approved"]), @last_synced_at)

    assert [%{"lastSyncedAt" => last_synced_at}] =
             response["data"]["fingerprintSyncStatuses"]["results"]

    assert {:ok, at, 0} = DateTime.from_iso8601(last_synced_at)
    assert DateTime.truncate(at, :second) == ~U[2026-11-13 07:30:00Z]
  end

  test "an approved user reads no sync time before the first sync" do
    response = run(build_conn(), user_holding!(["approved"]), @last_synced_at)

    assert response["data"]["fingerprintSyncStatuses"]["results"] == []
  end

  test "a user awaiting approval reads no sync time" do
    Repo.query!(
      "insert into operations.fingerprint_sync_status (last_synced_at) values ('2026-11-13 07:30:00Z')"
    )

    response = run(build_conn(), Factory.user!(), @last_synced_at)

    assert response["data"]["fingerprintSyncStatuses"]["results"] == []
  end

  test "a meeting reader reads the meeting's automatic attendance schedule" do
    Factory.meeting!(
      service_id: Factory.service!().id,
      auto_attendance_weekday: 5,
      auto_attendance_start_time: ~T[09:00:00],
      auto_attendance_end_time: ~T[11:00:00],
      auto_communion_start_time: ~T[07:00:00],
      auto_communion_end_time: ~T[09:00:00],
      auto_attendance_records_servants: true
    )

    response =
      run(build_conn(), user_holding!(["approved", "readAllData"]), """
      { meetings { results {
          autoAttendanceWeekday autoAttendanceStartTime autoAttendanceEndTime
          autoCommunionStartTime autoCommunionEndTime autoAttendanceRecordsServants
      } } }
      """)

    assert response["data"]["meetings"]["results"] == [
             %{
               "autoAttendanceWeekday" => 5,
               "autoAttendanceStartTime" => "09:00:00",
               "autoAttendanceEndTime" => "11:00:00",
               "autoCommunionStartTime" => "07:00:00",
               "autoCommunionEndTime" => "09:00:00",
               "autoAttendanceRecordsServants" => true
             }
           ]
  end
end
