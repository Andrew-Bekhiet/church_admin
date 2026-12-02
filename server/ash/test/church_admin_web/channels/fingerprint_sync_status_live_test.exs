defmodule ChurchAdminWeb.FingerprintSyncStatusLiveTest do
  use ChurchAdmin.LiveCase, async: false

  @last_synced_at """
  query fingerprintSyncStatuses {
    fingerprintSyncStatuses { results { keyset lastSyncedAt } }
  }
  """

  @never_synced "delete from operations.fingerprint_sync_status"

  setup %{writer: writer} do
    Postgrex.query!(writer, @never_synced, [])
    cleanup_sql([@never_synced])
  end

  defp mark_synced(writer, at) do
    Postgrex.query!(
      writer,
      """
      insert into operations.fingerprint_sync_status (last_synced_at) values ($1)
      on conflict (is_the_single_row) do update set last_synced_at = excluded.last_synced_at
      """,
      [at]
    )
  end

  defp synced_at(%{"fingerprintSyncStatuses" => %{"results" => [%{"lastSyncedAt" => at}]}}) do
    {:ok, at, 0} = DateTime.from_iso8601(at)
    DateTime.truncate(at, :second)
  end

  test "an approved user's sync time follows the first sync and every later one", %{
    writer: writer
  } do
    socket = join_as(user_with!(~w(approved)))

    assert {:ok, %{}} = register(socket, %{"ref" => "r1", "document" => @last_synced_at})

    assert_push "live:result", %{
      full: true,
      data: %{"fingerprintSyncStatuses" => %{"results" => []}}
    }

    mark_synced(writer, ~U[2026-11-13 07:30:00Z])
    assert_push "live:result", %{full: true, data: first}, 2_000
    assert synced_at(first) == ~U[2026-11-13 07:30:00Z]

    mark_synced(writer, ~U[2026-11-13 07:31:00Z])
    assert_push "live:result", %{full: true, data: later}, 2_000
    assert synced_at(later) == ~U[2026-11-13 07:31:00Z]
  end
end
