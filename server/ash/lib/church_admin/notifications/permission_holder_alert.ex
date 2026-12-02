defmodule ChurchAdmin.Notifications.PermissionHolderAlert do
  @moduledoc """
  What the alert workers share: the push targets (registration tokens and
  Firebase installation IDs) of the users holding a permission, one per kind
  and token, and delivering one message per target. `deliver_each/3` deletes
  every owner's row of a target FCM reports not registered, whatever else
  failed; a failed delete is logged, not raised. It returns the
  `{target, reason}` of every other failure for the worker to decide on.
  """

  require Ash.Query
  require Logger

  alias ChurchAdmin.Accounts.DeviceToken
  alias ChurchAdmin.Authz.Actor
  alias ChurchAdmin.Google.Messaging
  alias ChurchAdmin.Google.Messaging.Message

  @type failure :: {Message.target(), reason :: term()}

  @spec targets_of_holders(String.t()) :: [Message.target()]
  def targets_of_holders(permission) do
    DeviceToken
    |> Ash.Query.filter(exists(user.permissions, permission == ^permission))
    |> Ash.Query.select([:kind, :token])
    |> Ash.read!(actor: Actor.system(), page: false)
    |> Enum.map(&{&1.kind, &1.token})
    |> Enum.uniq()
  end

  @doc """
  Options: `delete_targets`, the function that deletes the not-registered
  targets of any owner (default: deleting their rows).
  """
  @spec deliver_each([Message.target()], (Message.target() -> Message.t()), keyword()) ::
          [failure()]
  def deliver_each(targets, build_message, opts \\ []) do
    delete_targets = Keyword.get(opts, :delete_targets, &delete_push_targets_of_any_owner/1)
    outcomes = Map.new(targets, &{&1, Messaging.send_message(build_message.(&1))})

    outcomes |> not_registered_targets() |> maybe_delete(delete_targets)

    for {target, {:error, reason}} <- outcomes,
        not not_registered?(target, reason),
        do: {target, reason}
  end

  defp not_registered_targets(outcomes),
    do: for({target, {:error, reason}} <- outcomes, not_registered?(target, reason), do: target)

  defp not_registered?({:registration_token, _token}, :registration_token_not_registered),
    do: true

  defp not_registered?({:installation_id, _token}, :installation_id_not_registered), do: true
  defp not_registered?(_target, _reason), do: false

  defp maybe_delete([], _delete_targets), do: :ok

  defp maybe_delete(targets, delete_targets) do
    case delete_targets.(targets) do
      :ok -> :ok
      {:error, error} -> log_prune_failure(error)
    end
  rescue
    error -> log_prune_failure(error)
  end

  defp log_prune_failure(error) do
    Logger.error("Failed to prune unregistered push targets: #{inspect(error)}")
  end

  defp delete_push_targets_of_any_owner(targets) do
    tokens_by_kind = Enum.group_by(targets, &elem(&1, 0), &elem(&1, 1))
    registration_tokens = Map.get(tokens_by_kind, :registration_token, [])
    installation_ids = Map.get(tokens_by_kind, :installation_id, [])

    DeviceToken
    |> Ash.Query.filter(
      (kind == :registration_token and token in ^registration_tokens) or
        (kind == :installation_id and token in ^installation_ids)
    )
    |> Ash.bulk_destroy(:destroy, %{}, actor: Actor.system(), return_errors?: true)
    |> case do
      %Ash.BulkResult{status: :success} -> :ok
      %Ash.BulkResult{errors: errors} -> {:error, errors}
    end
  end
end
