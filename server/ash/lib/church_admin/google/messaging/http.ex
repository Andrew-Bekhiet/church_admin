defmodule ChurchAdmin.Google.Messaging.Http do
  @moduledoc """
  FCM HTTP v1 `messages:send` over Req. As in the Firebase Admin SDK, the
  FCM error code `UNREGISTERED`, or a `NOT_FOUND` status without one, means
  the message's target is not registered.
  """

  @behaviour ChurchAdmin.Google.Messaging

  alias ChurchAdmin.Google.Client
  alias ChurchAdmin.Google.Config
  alias ChurchAdmin.Google.Error
  alias ChurchAdmin.Google.Messaging
  alias ChurchAdmin.Google.Messaging.Message

  @not_registered_codes ["UNREGISTERED", "NOT_FOUND"]

  @impl ChurchAdmin.Google.Messaging
  def send_message(%Message{} = message) do
    case Client.request(:messaging,
           method: :post,
           url: "/v1/projects/{project}/messages:send",
           path_params: [project: Config.project_id()],
           json: %{message: Message.to_fcm(message)}
         ) do
      {:ok, %Req.Response{body: %{"name" => name}}} ->
        {:ok, name}

      {:ok, %Req.Response{status: status}} ->
        {:error, %Error{api: :messaging, reason: :unexpected_response, status: status}}

      {:error, %Error{code: code}} when code in @not_registered_codes ->
        {:error, Messaging.not_registered(message)}

      {:error, error} ->
        {:error, error}
    end
  end
end
