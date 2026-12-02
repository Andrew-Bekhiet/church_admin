defmodule ChurchAdmin.Notifications.PermissionHolderAlertTest do
  use ChurchAdmin.DataCase, async: false

  import ChurchAdmin.Factory
  import Ash.Expr
  import ExUnit.CaptureLog

  alias ChurchAdmin.Accounts.DeviceToken
  alias ChurchAdmin.Google.Messaging
  alias ChurchAdmin.Google.Messaging.Message
  alias ChurchAdmin.Notifications.PermissionHolderAlert

  @permission "screenCaptureNotifications"

  setup do
    messaging = Application.fetch_env!(:church_admin, ChurchAdmin.Google.Config)[:messaging]

    put_messaging!(
      adapter: Messaging.Http,
      base_url: "http://fcm.test",
      req_options: [plug: {Req.Test, Messaging}, retry: false]
    )

    on_exit(fn -> put_messaging!(messaging) end)
  end

  defp put_messaging!(messaging) do
    config = Application.fetch_env!(:church_admin, ChurchAdmin.Google.Config)

    Application.put_env(
      :church_admin,
      ChurchAdmin.Google.Config,
      Keyword.put(config, :messaging, messaging)
    )
  end

  defp holder! do
    user = user!()
    permissions!(user, [@permission])
    user
  end

  defp seed_push_target!(user, {kind, token}),
    do: Ash.Seed.seed!(DeviceToken, %{uid: user.uid, kind: kind, token: token})

  defp push_targets_of(user) do
    uid = user.uid

    DeviceToken
    |> Ash.Query.do_filter(expr(uid == ^uid))
    |> Ash.read!(authorize?: false, page: false)
    |> Enum.map(&{&1.kind, &1.token})
    |> Enum.sort()
  end

  defp new_push_token, do: "push-token-#{System.unique_integer([:positive])}"

  defp answer_fcm(error_code_by_target \\ %{}) do
    parent = self()

    Req.Test.stub(Messaging, fn conn ->
      message = conn.body_params["message"]
      send(parent, {:fcm_request, message})
      target = message["fid"] || message["token"]

      case Map.fetch(error_code_by_target, target) do
        :error -> Req.Test.json(conn, %{"name" => "projects/test/messages/#{target}"})
        {:ok, {status, error_code}} -> fcm_error(conn, status, error_code)
      end
    end)
  end

  defp fcm_error(conn, status, error_code) do
    conn
    |> Plug.Conn.put_status(status)
    |> Req.Test.json(%{
      "error" => %{
        "code" => status,
        "status" => "ERROR",
        "details" => [
          %{
            "@type" => "type.googleapis.com/google.firebase.fcm.v1.FcmError",
            "errorCode" => error_code
          }
        ]
      }
    })
  end

  defp sent_requests do
    receive do
      {:fcm_request, message} -> [message | sent_requests()]
    after
      0 -> []
    end
  end

  defp message_to(target), do: %Message{target: target, title: "title", data: %{"code" => "test"}}

  defp deliver_to_holders(opts \\ []) do
    @permission
    |> PermissionHolderAlert.targets_of_holders()
    |> PermissionHolderAlert.deliver_each(&message_to/1, opts)
  end

  test "sends a token message to a registration token and an fid message to an installation id" do
    holder = holder!()
    registration_token = new_push_token()
    installation_id = new_push_token()
    seed_push_target!(holder, {:registration_token, registration_token})
    seed_push_target!(holder, {:installation_id, installation_id})
    answer_fcm()

    assert deliver_to_holders() == []

    assert sent_requests() |> Enum.map(&Map.take(&1, ["token", "fid"])) |> Enum.sort() ==
             Enum.sort([%{"token" => registration_token}, %{"fid" => installation_id}])
  end

  test "sends to both targets when a registration token and an installation id share one string" do
    shared_string = new_push_token()
    seed_push_target!(holder!(), {:registration_token, shared_string})
    seed_push_target!(holder!(), {:installation_id, shared_string})
    answer_fcm()

    assert deliver_to_holders() == []

    assert sent_requests() |> Enum.map(&Map.take(&1, ["token", "fid"])) |> Enum.sort() ==
             Enum.sort([%{"token" => shared_string}, %{"fid" => shared_string}])
  end

  test "sends nothing to a user who lacks the permission" do
    seed_push_target!(user!(), {:installation_id, new_push_token()})
    answer_fcm()

    deliver_to_holders()

    assert sent_requests() == []
  end

  test "sends one message to a registration token held by two permission holders" do
    shared_token = new_push_token()
    seed_push_target!(holder!(), {:registration_token, shared_token})
    seed_push_target!(holder!(), {:registration_token, shared_token})
    answer_fcm()

    deliver_to_holders()

    assert [%{"token" => ^shared_token}] = sent_requests()
  end

  test "removes targets reported unregistered and keeps targets that failed for other reasons" do
    holder = holder!()
    unregistered_token = new_push_token()
    unregistered_installation_id = new_push_token()
    failing_installation_id = new_push_token()
    healthy_token = new_push_token()

    for target <- [
          {:registration_token, unregistered_token},
          {:installation_id, unregistered_installation_id},
          {:installation_id, failing_installation_id},
          {:registration_token, healthy_token}
        ],
        do: seed_push_target!(holder, target)

    answer_fcm(%{
      unregistered_token => {404, "UNREGISTERED"},
      unregistered_installation_id => {404, "UNREGISTERED"},
      failing_installation_id => {500, "INTERNAL"}
    })

    deliver_to_holders()

    assert push_targets_of(holder) ==
             Enum.sort([
               {:installation_id, failing_installation_id},
               {:registration_token, healthy_token}
             ])
  end

  test "keeps a target answered with an invalid-argument code" do
    holder = holder!()
    target = {:registration_token, new_push_token()}
    seed_push_target!(holder, target)
    answer_fcm(%{elem(target, 1) => {400, "INVALID_ARGUMENT"}})

    deliver_to_holders()

    assert push_targets_of(holder) == [target]
  end

  test "removes a registration token held by two permission holders from both when it is unregistered" do
    first_holder = holder!()
    second_holder = holder!()
    shared_token = new_push_token()
    seed_push_target!(first_holder, {:registration_token, shared_token})
    seed_push_target!(second_holder, {:registration_token, shared_token})
    answer_fcm(%{shared_token => {404, "UNREGISTERED"}})

    deliver_to_holders()

    assert push_targets_of(first_holder) == []
    assert push_targets_of(second_holder) == []
  end

  test "keeps a row of the other kind that shares the unregistered target's token" do
    holder = holder!()
    bystander = user!()
    shared_token = new_push_token()
    seed_push_target!(holder, {:registration_token, shared_token})
    seed_push_target!(bystander, {:installation_id, shared_token})
    answer_fcm(%{shared_token => {404, "UNREGISTERED"}})

    deliver_to_holders()

    assert push_targets_of(holder) == []
    assert push_targets_of(bystander) == [{:installation_id, shared_token}]
  end

  test "still returns the other delivery failures when pruning fails, and logs the prune failure" do
    holder = holder!()
    unregistered = {:registration_token, new_push_token()}
    failing = {:installation_id, new_push_token()}
    seed_push_target!(holder, unregistered)
    seed_push_target!(holder, failing)

    answer_fcm(%{
      elem(unregistered, 1) => {404, "UNREGISTERED"},
      elem(failing, 1) => {500, "INTERNAL"}
    })

    parent = self()

    reject_prune = fn targets ->
      send(parent, {:prune_attempted, targets})
      raise "delete rejected"
    end

    log =
      capture_log(fn ->
        assert [{^failing, _reason}] = deliver_to_holders(delete_targets: reject_prune)
      end)

    assert log =~ "Failed to prune unregistered push targets"
    assert_received {:prune_attempted, [^unregistered]}
    assert push_targets_of(holder) == Enum.sort([unregistered, failing])
  end
end
