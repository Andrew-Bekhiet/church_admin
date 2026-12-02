defmodule ChurchAdmin.Accounts.Actions.RegisterFirebaseInstallation do
  @moduledoc """
  Takes this device's Firebase installation ID for the acting user, in one
  transaction: other users' rows for it go when their session (the ID
  token's `auth_time`) is unknown or not later than this one, the user's
  registration tokens go, and the user's row is written unless it came from a
  later session. A later session of another user holds the one-owner index,
  so the claim rolls back and answers false. It is tried twice, because a
  concurrent claim from an older session can hold the index while this one
  inserts and has committed by the second try. Any other failure, returned
  or raised, is logged and answered `push/installation-registration-failed`.
  """

  use Ash.Resource.Actions.Implementation

  require Logger

  import Ash.Expr

  alias ChurchAdmin.Accounts.DeviceToken
  alias ChurchAdmin.Errors.{Codes, DomainError}

  @one_owner_per_installation_id_index "users_fcm_tokens_one_owner_per_installation_id_idx"

  @spec one_owner_per_installation_id_index() :: String.t()
  def one_owner_per_installation_id_index, do: @one_owner_per_installation_id_index

  @impl Ash.Resource.Actions.Implementation
  def run(input, _opts, %{actor: %{uid: uid, principal: %{claims: %{"auth_time" => auth_time}}}}) do
    case input.arguments.installation_id do
      "" ->
        {:error, DomainError.exception(code: Codes.push_invalid_installation_id())}

      installation_id ->
        claim = %{
          uid: uid,
          installation_id: installation_id,
          session_started_at: DateTime.from_unix!(auth_time)
        }

        claim |> try_claim_twice() |> answer(uid)
    end
  end

  defp try_claim_twice(claim) do
    case try_claim(claim) do
      {:ok, false} -> try_claim(claim)
      outcome -> outcome
    end
  rescue
    error -> {:error, error}
  end

  defp answer({:ok, true}, _uid), do: {:ok, true}

  defp answer({:ok, false}, uid) do
    Logger.warning(
      "Ignored a registration from a session older than the installation's owner: #{uid}"
    )

    {:ok, false}
  end

  defp answer({:error, error}, uid) do
    Logger.error("Could not register Firebase installation for #{uid}: #{inspect(error)}")
    {:error, DomainError.exception(code: Codes.push_installation_registration_failed())}
  end

  defp try_claim(claim) do
    DeviceToken
    |> Ash.DataLayer.transaction(fn ->
      with :ok <- delete_installation_id_of_older_sessions_of_other_users(claim),
           :ok <- delete_registration_tokens_of_user(claim),
           {:ok, _row} <- write_installation_id_row(claim) do
        true
      else
        {:error, error} -> Ash.DataLayer.rollback(DeviceToken, error)
      end
    end)
    |> case do
      {:ok, true} ->
        {:ok, true}

      {:error, error} ->
        if installation_id_held_by_another_owner?(error), do: {:ok, false}, else: {:error, error}
    end
  end

  defp delete_installation_id_of_older_sessions_of_other_users(claim) do
    %{uid: uid, installation_id: installation_id, session_started_at: session_started_at} = claim

    destroy_all(
      expr(
        kind == :installation_id and token == ^installation_id and uid != ^uid and
          (is_nil(owner_session_started_at) or owner_session_started_at <= ^session_started_at)
      )
    )
  end

  defp delete_registration_tokens_of_user(%{uid: uid}),
    do: destroy_all(expr(kind == :registration_token and uid == ^uid))

  defp destroy_all(filter) do
    DeviceToken
    |> Ash.Query.do_filter(filter)
    |> Ash.bulk_destroy(:destroy, %{}, authorize?: false, return_errors?: true)
    |> case do
      %Ash.BulkResult{status: :success} -> :ok
      %Ash.BulkResult{errors: errors} -> {:error, Ash.Error.to_error_class(errors)}
    end
  end

  defp write_installation_id_row(claim) do
    DeviceToken
    |> Ash.Changeset.for_create(
      :claim_firebase_installation,
      %{
        uid: claim.uid,
        token: claim.installation_id,
        owner_session_started_at: claim.session_started_at
      },
      authorize?: false
    )
    |> Ash.create()
  end

  defp installation_id_held_by_another_owner?(%{errors: errors}) when is_list(errors),
    do: Enum.any?(errors, &installation_id_held_by_another_owner?/1)

  defp installation_id_held_by_another_owner?(%Ash.Error.Changes.InvalidAttribute{
         private_vars: private_vars
       }),
       do: private_vars[:constraint] == @one_owner_per_installation_id_index

  defp installation_id_held_by_another_owner?(_error), do: false
end
