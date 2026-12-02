defmodule ChurchAdmin.Google.Messaging.Message do
  @moduledoc """
  One FCM notification to one push target: an FCM registration token (sent
  as `token`) or a Firebase installation ID (sent as `fid`). FCM requires
  string data values.
  """

  @type target_kind :: :registration_token | :installation_id
  @type target :: {target_kind(), String.t()}

  @type t :: %__MODULE__{
          target: target(),
          title: String.t() | nil,
          body: String.t() | nil,
          data: %{String.t() => String.t()}
        }

  @enforce_keys [:target]
  defstruct [:target, :title, :body, data: %{}]

  @spec to_fcm(t()) :: map()
  def to_fcm(%__MODULE__{target: {kind, token}} = message) do
    Map.put(
      %{notification: %{title: message.title, body: message.body}, data: message.data},
      fcm_target_field(kind),
      token
    )
  end

  defp fcm_target_field(:registration_token), do: :token
  defp fcm_target_field(:installation_id), do: :fid
end
