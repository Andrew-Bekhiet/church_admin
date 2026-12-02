defmodule ChurchAdminWeb.Graphql.UserTypeQueryTest do
  use ChurchAdminWeb.ConnCase, async: false

  import Ash.Expr

  alias ChurchAdmin.Accounts.User
  alias ChurchAdmin.{Factory, FirebaseTokens}

  defp run(conn, document, user) do
    claims = user |> Factory.firebase_account!() |> FirebaseTokens.valid_claims()

    conn
    |> put_req_header("authorization", "Bearer " <> FirebaseTokens.unsigned(claims))
    |> post("/gql", %{"query" => document})
    |> json_response(200)
  end

  defp fingerprint_bot do
    User
    |> Ash.Query.do_filter(expr(auth_id == "non-human:fingerprint_bot"))
    |> Ash.read_one!(authorize?: false)
  end

  @users "{ users { results { uid userType } } }"

  test "a user reads each user's type, the baseline's fingerprint bot among them", %{conn: conn} do
    reader = Factory.user!()
    Factory.permissions!(reader, ["approved"])
    bot = fingerprint_bot()

    response = run(conn, @users, reader)

    refute Map.has_key?(response, "errors")
    types = Map.new(response["data"]["users"]["results"], &{&1["uid"], &1["userType"]})

    assert types[bot.uid] == "fingerprint_bot"
    assert types[reader.uid] == "human"
  end

  test "a user's type defaults to human" do
    assert %{user_type: "human"} = Factory.user!()
  end
end
