defmodule ChurchAdminWeb.FingerprintPunchesController do
  @moduledoc """
  `POST /api/fingerprint/punches`, where the BioTime poller
  (`server/fingerprint_sync`) sends punches. It authenticates with the
  `X-Fingerprint-Sync-Secret` header against `FINGERPRINT_SYNC_SECRET`, not
  a user token: 401 for a missing or wrong secret (or none configured), 400
  for a body that is not a batch, 500 when recording fails, else 200 with
  what became of each punch.
  """

  use ChurchAdminWeb, :controller

  require Logger

  alias ChurchAdmin.Attendance.FingerprintSync.{PunchesRequest, RecordPunches}

  def record(conn, _params) do
    with :ok <- authenticate(conn),
         {:ok, request} <- parse(conn.body_params),
         {:ok, report} <- record_punches(request) do
      json(conn, %{
        matchedAWindow: report.matched_a_window,
        matchedNoWindow: report.matched_no_window,
        ignoredMalformed: report.ignored_malformed,
        ignoredTooOld: report.ignored_too_old,
        ignoredInFuture: report.ignored_in_future,
        ignoredUnlinkedEmployeeCode: report.ignored_unlinked_employee_code
      })
    else
      {:error, status} -> send_resp(conn, status, "")
    end
  end

  defp authenticate(conn) do
    case Application.get_env(:church_admin, :fingerprint_sync_secret) do
      configured when configured in [nil, ""] ->
        Logger.error("FINGERPRINT_SYNC_SECRET is not configured, rejecting request")
        {:error, 401}

      configured ->
        if same_secret?(get_req_header(conn, "x-fingerprint-sync-secret"), configured) do
          :ok
        else
          Logger.error("Invalid or missing fingerprint sync secret")
          {:error, 401}
        end
    end
  end

  defp same_secret?([received | _], configured) do
    received
    |> fixed_length_digest()
    |> Plug.Crypto.secure_compare(fixed_length_digest(configured))
  end

  defp same_secret?([], _configured), do: false

  defp fixed_length_digest(secret), do: :crypto.hash(:sha256, secret)

  defp parse(body) do
    case PunchesRequest.parse(body) do
      {:ok, request} ->
        {:ok, request}

      :error ->
        Logger.error("Malformed fingerprint punches request")
        {:error, 400}
    end
  end

  defp record_punches(request) do
    case RecordPunches.record_and_mark_synced(request, DateTime.utc_now()) do
      {:ok, report} -> {:ok, report}
      {:error, error} -> fail_to_record(error)
    end
  rescue
    error -> fail_to_record(error)
  end

  defp fail_to_record(error) do
    Logger.error("Failed to record fingerprint punches: #{inspect(error)}")
    {:error, 500}
  end
end
