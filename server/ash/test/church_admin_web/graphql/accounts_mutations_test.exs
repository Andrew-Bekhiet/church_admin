defmodule ChurchAdminWeb.Graphql.AccountsMutationsTest do
  use ChurchAdminWeb.ConnCase, async: false

  import ChurchAdmin.AccountsCase,
    only: [user_with!: 0, user_with!: 1, stub_identity_toolkit: 0, permission_names: 1]

  import Ash.Expr

  alias ChurchAdmin.{Factory, FirebaseTokens}
  alias ChurchAdmin.Accounts.{DeviceToken, Invitation, User}

  defp run(conn, document, variables, claims) do
    token = claims |> FirebaseTokens.valid_claims() |> FirebaseTokens.unsigned()

    conn
    |> put_req_header("authorization", "Bearer " <> token)
    |> post("/gql", %{"query" => document, "variables" => variables})
    |> json_response(200)
  end

  defp as_user(user), do: Factory.firebase_account!(user)

  defp first_code(%{"errors" => [error | _]}), do: error["extensions"]["code"]

  @create_user """
  mutation CreateUser($input: CreateUserInput!) {
    createUser(input: $input) { result { uid name email person { name isServant } } }
  }
  """

  test "createUser creates the user and answers with it", %{conn: conn} do
    manager = user_with!()
    service = Factory.service!()

    response =
      run(
        conn,
        @create_user,
        %{
          "input" => %{
            "name" => "Graph servant",
            "email" => "graph@example.com",
            "permissions" => ["approved"],
            "adminOn" => [%{"adminOnService" => service.id, "serviceAllowEdit" => true}],
            "newPerson" => %{"name" => "Graph servant", "gender" => true}
          }
        },
        as_user(manager)
      )

    assert %{"name" => "Graph servant", "person" => %{"isServant" => true}} =
             response["data"]["createUser"]["result"]
  end

  test "a rejected createUser reports the domain code at the root", %{conn: conn} do
    onboarder = user_with!(~w(approved onboardUsers))

    response =
      run(
        conn,
        @create_user,
        %{"input" => %{"name" => "x", "newPerson" => %{"name" => "x", "gender" => true}}},
        as_user(onboarder)
      )

    assert first_code(response) == "invitation/scope-required"
  end

  test "updateUserPermissions takes the desired permissions", %{conn: conn} do
    manager = user_with!()
    user = Factory.user!()

    response =
      run(
        conn,
        """
        mutation Update($id: ID!, $input: UpdateUserPermissionsInput) {
          updateUserPermissions(id: $id, input: $input) { result { uid } }
        }
        """,
        %{"id" => user.uid, "input" => %{"permissions" => ["approved", "readAllData"]}},
        as_user(manager)
      )

    refute response["errors"]
    assert permission_names(user) == ["approved", "readAllData"]
  end

  describe "an automated account" do
    @create_invitation """
    mutation Invite($input: CreateInvitationInput!) {
      createInvitation(input: $input) { result { userUid code } }
    }
    """

    @update_permissions """
    mutation Update($id: ID!, $input: UpdateUserPermissionsInput) {
      updateUserPermissions(id: $id, input: $input) { result { uid } }
    }
    """

    defp fingerprint_bot do
      User
      |> Ash.Query.do_filter(expr(user_type == "fingerprint_bot"))
      |> Ash.read_one!(authorize?: false)
    end

    defp invite(conn, user, manager) do
      expires_at = DateTime.utc_now() |> DateTime.add(7, :day) |> DateTime.to_iso8601()

      run(
        conn,
        @create_invitation,
        %{"input" => %{"userUid" => user.uid, "expiresAt" => expires_at}},
        as_user(manager)
      )
    end

    defp invitation_count(user) do
      Invitation
      |> Ash.Query.do_filter(expr(user_uid == ^user.uid))
      |> Ash.count!(authorize?: false)
    end

    test "cannot be invited, while a human can", %{conn: conn} do
      manager = user_with!()
      human = Factory.user!()
      bot = fingerprint_bot()

      assert %{"userUid" => human_uid} =
               invite(conn, human, manager)["data"]["createInvitation"]["result"]

      assert human_uid == human.uid

      assert first_code(invite(build_conn(), bot, manager)) == "forbidden"
      assert invitation_count(bot) == 0
    end

    test "gets no permissions or scopes", %{conn: conn} do
      manager = user_with!()
      bot = fingerprint_bot()
      service = Factory.service!()

      response =
        run(
          conn,
          @update_permissions,
          %{
            "id" => bot.uid,
            "input" => %{
              "permissions" => ["approved", "readAllData"],
              "adminOn" => [%{"adminOnService" => service.id, "serviceAllowEdit" => true}]
            }
          },
          as_user(manager)
        )

      assert first_code(response) == "forbidden"
      assert permission_names(bot) == []
    end
  end

  test "applyInvitationCode is open to an account without a user and hides why it fails",
       %{conn: conn} do
    stub_identity_toolkit()

    response =
      run(
        conn,
        "mutation { applyInvitationCode(input: {code: \"AAAA-BBBB-CCCC\"}) { uid } }",
        %{},
        %{"x-hasura-user-id" => nil, "sub" => "firebase-graphql-claim"}
      )

    assert first_code(response) == "invitation/not-claimable"
  end

  test "the seventh invitation attempt is rate_limited", %{conn: conn} do
    claims = %{"x-hasura-user-id" => nil, "sub" => "firebase-graphql-limit"}
    document = "mutation { applyInvitationCode(input: {code: \"AAAA-BBBB-CCCC\"}) { uid } }"

    for _ <- 1..6, do: run(conn, document, %{}, claims)

    assert first_code(run(conn, document, %{}, claims)) == "rate_limited"
  end

  test "an anonymous request may not delete an account", %{conn: conn} do
    response =
      conn
      |> post("/gql", %{"query" => "mutation { deleteMyAccount }"})
      |> json_response(200)

    assert first_code(response) == "forbidden"
  end

  test "registerFirebaseInstallation records the installation id from the session the ID token started",
       %{conn: conn} do
    user = user_with!(["approved"])
    auth_time = System.os_time(:second) - 600

    response =
      run(
        conn,
        "mutation { registerFirebaseInstallation(input: {installationId: \"fid-1\"}) }",
        %{},
        user |> as_user() |> Map.put("auth_time", auth_time)
      )

    assert response["data"]["registerFirebaseInstallation"] == true

    assert [%DeviceToken{kind: :installation_id, owner_session_started_at: session_started_at}] =
             Ash.read!(DeviceToken, authorize?: false, page: false)

    assert DateTime.to_unix(session_started_at) == auth_time
  end
end
