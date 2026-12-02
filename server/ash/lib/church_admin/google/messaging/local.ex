defmodule ChurchAdmin.Google.Messaging.Local do
  @moduledoc """
  Stands in for FCM in dev and test, which has no emulator. Every message is
  logged. With `local_delivery: :test_process` it is also sent as
  `{:fcm_message, message}` to the test process that (directly or through
  `$callers`) made the call, and a target whose token was built by
  `unregistered_token/1` answers that it is not registered, so pruning can be
  tested.
  """

  @behaviour ChurchAdmin.Google.Messaging

  require Logger

  alias ChurchAdmin.Google.{Config, Messaging}
  alias ChurchAdmin.Google.Messaging.Message

  @unregistered_prefix "unregistered-push-target:"

  @spec unregistered_token(String.t()) :: String.t()
  def unregistered_token(suffix), do: @unregistered_prefix <> suffix

  @impl ChurchAdmin.Google.Messaging
  def send_message(%Message{} = message) do
    Logger.info("FCM message not sent (local messaging): #{inspect(message)}")

    case Config.local_messaging_delivery() do
      :test_process -> deliver_to_test_process(message)
      :log -> {:ok, local_message_name()}
    end
  end

  defp deliver_to_test_process(message) do
    send(test_process(), {:fcm_message, message})

    {_kind, token} = message.target

    if String.starts_with?(token, @unregistered_prefix),
      do: {:error, Messaging.not_registered(message)},
      else: {:ok, local_message_name()}
  end

  defp test_process, do: List.last([self() | Process.get(:"$callers", [])])

  defp local_message_name,
    do: "projects/#{Config.project_id()}/messages/local-#{System.unique_integer([:positive])}"
end
