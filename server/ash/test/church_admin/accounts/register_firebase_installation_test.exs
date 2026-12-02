defmodule ChurchAdmin.Accounts.RegisterFirebaseInstallationTest do
  use ChurchAdmin.AccountsCase, async: false

  import Ash.Expr
  import ExUnit.CaptureLog

  alias ChurchAdmin.Accounts.DeviceToken
  alias ChurchAdmin.Auth.Principal
  alias ChurchAdmin.Authz.Actor

  @earlier_session ~U[2026-11-20 10:00:00Z]
  @middle_session ~U[2026-11-20 11:00:00Z]
  @later_session ~U[2026-11-20 12:00:00Z]

  defp signed_in_at(user, session_started_at) do
    %{
      actor_for(user)
      | principal: %Principal{
          auth_id: "firebase-#{user.uid}",
          uid: user.uid,
          claims: %{"auth_time" => DateTime.to_unix(session_started_at)}
        }
    }
  end

  defp register(user, installation_id, session_started_at) do
    Accounts.register_firebase_installation(installation_id,
      actor: signed_in_at(user, session_started_at)
    )
  end

  defp seed_push_target!(user, kind, token),
    do: Ash.Seed.seed!(DeviceToken, %{uid: user.uid, kind: kind, token: token})

  defp owners_of_installation_id(installation_id) do
    DeviceToken
    |> Ash.Query.do_filter(expr(kind == :installation_id and token == ^installation_id))
    |> Ash.read!(authorize?: false, page: false)
    |> Enum.map(& &1.uid)
  end

  defp push_targets_of(user) do
    uid = user.uid

    DeviceToken
    |> Ash.Query.do_filter(expr(uid == ^uid))
    |> Ash.read!(authorize?: false, page: false)
    |> Enum.map(&{&1.kind, &1.token})
    |> Enum.sort()
  end

  defp new_push_token, do: "push-token-#{System.unique_integer([:positive])}"

  test "takes the installation id over from an owner registered before session times were recorded" do
    previous_owner = user_with!(["approved"])
    new_owner = user_with!(["approved"])
    installation_id = new_push_token()
    seed_push_target!(previous_owner, :installation_id, installation_id)

    assert {:ok, true} = register(new_owner, installation_id, @later_session)

    assert owners_of_installation_id(installation_id) == [new_owner.uid]
  end

  test "takes the installation id over from an owner whose session started earlier" do
    previous_owner = user_with!(["approved"])
    new_owner = user_with!(["approved"])
    installation_id = new_push_token()
    {:ok, true} = register(previous_owner, installation_id, @earlier_session)

    assert {:ok, true} = register(new_owner, installation_id, @later_session)

    assert owners_of_installation_id(installation_id) == [new_owner.uid]
  end

  test "leaves the owner and the caller's registration tokens alone when the owner's session started later" do
    current_owner = user_with!(["approved"])
    stale_caller = user_with!(["approved"])
    installation_id = new_push_token()
    stale_caller_token = new_push_token()
    seed_push_target!(stale_caller, :registration_token, stale_caller_token)
    {:ok, true} = register(current_owner, installation_id, @later_session)

    log =
      capture_log(fn ->
        assert {:ok, false} = register(stale_caller, installation_id, @earlier_session)
      end)

    assert log =~ "older than the installation's owner"
    assert owners_of_installation_id(installation_id) == [current_owner.uid]
    assert push_targets_of(stale_caller) == [{:registration_token, stale_caller_token}]
  end

  test "takes the installation id over from an owner whose session started at the same second" do
    previous_owner = user_with!(["approved"])
    new_owner = user_with!(["approved"])
    installation_id = new_push_token()
    {:ok, true} = register(previous_owner, installation_id, @later_session)

    assert {:ok, true} = register(new_owner, installation_id, @later_session)

    assert owners_of_installation_id(installation_id) == [new_owner.uid]
  end

  test "keeps the owner's later session time when the owner's own earlier session registers again" do
    owner = user_with!(["approved"])
    user_of_middle_session = user_with!(["approved"])
    installation_id = new_push_token()
    {:ok, true} = register(owner, installation_id, @later_session)
    {:ok, true} = register(owner, installation_id, @earlier_session)

    capture_log(fn ->
      assert {:ok, false} = register(user_of_middle_session, installation_id, @middle_session)
    end)

    assert owners_of_installation_id(installation_id) == [owner.uid]
  end

  test "the owner's own earlier session still replaces the owner's registration tokens" do
    owner = user_with!(["approved"])
    installation_id = new_push_token()
    {:ok, true} = register(owner, installation_id, @later_session)
    seed_push_target!(owner, :registration_token, new_push_token())

    assert {:ok, true} = register(owner, installation_id, @earlier_session)

    assert push_targets_of(owner) == [{:installation_id, installation_id}]
  end

  test "removes the claiming user's registration tokens but not other users' tokens or installation ids" do
    claiming_user = user_with!(["approved"])
    other_user = user_with!(["approved"])
    other_device_installation_id = new_push_token()
    other_user_token = new_push_token()
    other_user_installation_id = new_push_token()
    seed_push_target!(claiming_user, :registration_token, new_push_token())
    seed_push_target!(claiming_user, :installation_id, other_device_installation_id)
    seed_push_target!(other_user, :registration_token, other_user_token)
    seed_push_target!(other_user, :installation_id, other_user_installation_id)
    installation_id = new_push_token()

    {:ok, true} = register(claiming_user, installation_id, @later_session)

    assert push_targets_of(claiming_user) ==
             Enum.sort([
               {:installation_id, installation_id},
               {:installation_id, other_device_installation_id}
             ])

    assert push_targets_of(other_user) ==
             Enum.sort([
               {:registration_token, other_user_token},
               {:installation_id, other_user_installation_id}
             ])
  end

  test "succeeds again when the same session claims the same installation id twice" do
    user = user_with!(["approved"])
    installation_id = new_push_token()
    {:ok, true} = register(user, installation_id, @later_session)

    assert {:ok, true} = register(user, installation_id, @later_session)

    assert push_targets_of(user) == [{:installation_id, installation_id}]
  end

  test "registers the installation id without its surrounding whitespace" do
    user = user_with!(["approved"])
    installation_id = new_push_token()

    {:ok, true} = register(user, "  #{installation_id} ", @later_session)

    assert push_targets_of(user) == [{:installation_id, installation_id}]
  end

  for blank <- ["", "   "] do
    test "a blank installation id #{inspect(blank)} is rejected as invalid" do
      user = user_with!(["approved"])

      assert {:error, error} = register(user, unquote(blank), @later_session)

      assert codes(error) == ["push/invalid-installation-id"]
      assert push_targets_of(user) == []
    end
  end

  test "a user waiting for approval is refused" do
    unapproved = Factory.user!()

    assert {:error, error} = register(unapproved, new_push_token(), @later_session)

    assert codes(error) == ["forbidden"]
    assert push_targets_of(unapproved) == []
  end

  test "an anonymous caller is refused" do
    assert {:error, error} = Accounts.register_firebase_installation(new_push_token(), actor: nil)

    assert codes(error) == ["forbidden"]
  end

  test "a registered installation id is readable only by its owner" do
    owner = user_with!(["approved"])
    other = user_with!(["approved"])
    {:ok, true} = register(owner, new_push_token(), @later_session)

    assert [_] = Ash.read!(DeviceToken, actor: actor_for(owner), page: false)
    assert [] = Ash.read!(DeviceToken, actor: actor_for(other), page: false)
  end

  test "a write the database refuses is reported as a failed registration, not as a lost claim" do
    uid_without_user = Ash.UUIDv7.generate()

    actor = %Actor{
      uid: uid_without_user,
      approved?: true,
      principal: %Principal{
        auth_id: "firebase-#{uid_without_user}",
        uid: uid_without_user,
        claims: %{"auth_time" => DateTime.to_unix(@later_session)}
      }
    }

    log =
      capture_log(fn ->
        assert {:error, error} =
                 Accounts.register_firebase_installation(new_push_token(), actor: actor)

        assert codes(error) == ["push/installation-registration-failed"]
      end)

    assert log =~ "Could not register Firebase installation"
  end

  test "a claim that raises is reported as a failed registration" do
    user = user_with!(["approved"])
    actor = signed_in_at(user, @later_session)
    installation_id = new_push_token()
    Ecto.Adapters.SQL.Sandbox.mode(ChurchAdmin.Repo, :manual)
    test_process = self()

    log =
      capture_log(fn ->
        spawn(fn ->
          outcome = Accounts.register_firebase_installation(installation_id, actor: actor)
          send(test_process, {:registered, outcome})
        end)

        assert_receive {:registered, {:error, error}}, 5_000
        assert codes(error) == ["push/installation-registration-failed"]
      end)

    assert log =~ "Could not register Firebase installation"
  end
end
