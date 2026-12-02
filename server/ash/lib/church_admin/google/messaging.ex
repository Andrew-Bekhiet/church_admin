defmodule ChurchAdmin.Google.Messaging do
  @moduledoc """
  Push notifications through FCM HTTP v1, one message per push target.
  `{:error, :registration_token_not_registered}` and
  `{:error, :installation_id_not_registered}` mean the target is gone and the
  caller should delete it.
  """

  alias ChurchAdmin.Google.Config
  alias ChurchAdmin.Google.Error
  alias ChurchAdmin.Google.Messaging.Message

  @type result :: {:ok, message_name :: String.t()} | {:error, not_registered() | Error.t()}

  @type not_registered :: :registration_token_not_registered | :installation_id_not_registered

  @callback send_message(Message.t()) :: result()

  @spec send_message(Message.t()) :: result()
  def send_message(%Message{} = message), do: Config.adapter(:messaging).send_message(message)

  @spec not_registered(Message.t()) :: not_registered()
  def not_registered(%Message{target: {:registration_token, _token}}),
    do: :registration_token_not_registered

  def not_registered(%Message{target: {:installation_id, _token}}),
    do: :installation_id_not_registered
end
