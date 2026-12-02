defmodule ChurchAdminWeb.Graphql.FingerprintIdsTest do
  use ChurchAdminWeb.ConnCase, async: false

  alias ChurchAdmin.{Factory, FirebaseTokens}
  alias ChurchAdmin.People.PersonFingerprintId

  setup do
    in_service = Factory.service!()
    member = Factory.person!()
    Factory.in_service!(member, in_service)
    outsider = Factory.person!()

    users = %{
      manages_everyone: user_holding!(["manageFingerprintIds", "readAllData", "writeAllData"]),
      manages_the_service: user_holding!(["manageFingerprintIds"]),
      edits_without_managing: user_holding!(["readAllData", "writeAllData"]),
      manages_but_only_reads: user_holding!(["manageFingerprintIds", "readAllData"])
    }

    Factory.grant!(users.manages_the_service, :service, in_service.id, edit?: true)

    {:ok, users: users, member: member, outsider: outsider}
  end

  defp user_holding!(permissions) do
    user = Factory.user!()
    Factory.permissions!(user, ["approved" | permissions])
    user
  end

  defp run(conn, user, document, variables \\ %{}) do
    claims = user |> Factory.firebase_account!() |> FirebaseTokens.valid_claims()

    conn
    |> put_req_header("authorization", "Bearer " <> FirebaseTokens.unsigned(claims))
    |> post("/gql", %{"query" => document, "variables" => variables})
    |> json_response(200)
  end

  defp link!(person, employee_code, added_by) do
    Ash.Seed.seed!(PersonFingerprintId, %{
      person_id: person.id,
      employee_code: employee_code,
      added_by: added_by.uid
    })
  end

  @read """
  query ($personId: ID!) {
    personFingerprintIds(filter: {personId: {eq: $personId}}) {
      results { id employeeCode addedAt addedBy addedByUser { uid name } }
    }
  }
  """

  @add """
  mutation ($personId: ID!, $employeeCode: String!) {
    addPersonFingerprintId(input: {personId: $personId, employeeCode: $employeeCode}) {
      result { id employeeCode addedBy }
    }
  }
  """

  @remove """
  mutation ($id: ID!) { removePersonFingerprintId(id: $id) { result { id } } }
  """

  defp employee_codes_read(conn, user, person) do
    %{"data" => %{"personFingerprintIds" => %{"results" => rows}}} =
      run(conn, user, @read, %{"personId" => person.id})

    Enum.map(rows, & &1["employeeCode"])
  end

  defp error_code(response), do: get_in(response, ["errors", Access.at(0), "extensions", "code"])

  describe "reading" do
    test "a manager reads the codes of the persons they may edit, with who added them", ctx do
      link!(ctx.member, "1042", ctx.users.manages_everyone)

      %{"data" => %{"personFingerprintIds" => %{"results" => [row]}}} =
        run(build_conn(), ctx.users.manages_everyone, @read, %{"personId" => ctx.member.id})

      assert %{
               "employeeCode" => "1042",
               "addedBy" => added_by,
               "addedByUser" => %{"uid" => added_by}
             } = row

      assert added_by == ctx.users.manages_everyone.uid
    end

    test "a service manager reads the codes of the service's persons and no one else's", ctx do
      link!(ctx.member, "1042", ctx.users.manages_everyone)
      link!(ctx.outsider, "2042", ctx.users.manages_everyone)

      assert employee_codes_read(build_conn(), ctx.users.manages_the_service, ctx.member) == [
               "1042"
             ]

      assert employee_codes_read(build_conn(), ctx.users.manages_the_service, ctx.outsider) == []
    end

    test "an editor without manageFingerprintIds and a holder who cannot edit read no codes",
         ctx do
      link!(ctx.member, "1042", ctx.users.manages_everyone)

      assert employee_codes_read(build_conn(), ctx.users.edits_without_managing, ctx.member) == []
      assert employee_codes_read(build_conn(), ctx.users.manages_but_only_reads, ctx.member) == []
    end
  end

  describe "adding" do
    test "links the code to the person, added by the caller", ctx do
      response =
        run(build_conn(), ctx.users.manages_the_service, @add, %{
          "personId" => ctx.member.id,
          "employeeCode" => "1042"
        })

      assert %{"employeeCode" => "1042", "addedBy" => added_by} =
               response["data"]["addPersonFingerprintId"]["result"]

      assert added_by == ctx.users.manages_the_service.uid
      assert employee_codes_read(build_conn(), ctx.users.manages_everyone, ctx.member) == ["1042"]
    end

    test "refuses a person the manager may not edit, and a caller without the permission", ctx do
      refused = [
        {ctx.users.manages_the_service, ctx.outsider},
        {ctx.users.edits_without_managing, ctx.member},
        {ctx.users.manages_but_only_reads, ctx.member}
      ]

      for {user, person} <- refused do
        response =
          run(build_conn(), user, @add, %{"personId" => person.id, "employeeCode" => "1042"})

        assert error_code(response) == "forbidden"
      end

      assert employee_codes_read(build_conn(), ctx.users.manages_everyone, ctx.member) == []
      assert employee_codes_read(build_conn(), ctx.users.manages_everyone, ctx.outsider) == []
    end

    test "refuses a code another person already holds as taken", ctx do
      link!(ctx.outsider, "1042", ctx.users.manages_everyone)

      response =
        run(build_conn(), ctx.users.manages_everyone, @add, %{
          "personId" => ctx.member.id,
          "employeeCode" => "1042"
        })

      assert error_code(response) == "fingerprint/employee-code-taken"
    end

    test "refuses a blank code or one with surrounding spaces as invalid", ctx do
      for employee_code <- ["", "   ", " 1042"] do
        response =
          run(build_conn(), ctx.users.manages_everyone, @add, %{
            "personId" => ctx.member.id,
            "employeeCode" => employee_code
          })

        assert error_code(response) == "fingerprint/employee-code-invalid",
               "#{inspect(employee_code)} gave #{inspect(response)}"
      end

      assert employee_codes_read(build_conn(), ctx.users.manages_everyone, ctx.member) == []
    end
  end

  describe "removing" do
    test "a manager removes a code of a person they may edit", ctx do
      link = link!(ctx.member, "1042", ctx.users.manages_everyone)

      response = run(build_conn(), ctx.users.manages_the_service, @remove, %{"id" => link.id})

      assert response["data"]["removePersonFingerprintId"]["result"] == %{"id" => link.id}
      assert employee_codes_read(build_conn(), ctx.users.manages_everyone, ctx.member) == []
    end

    test "a code of a person outside the manager's scope stays linked", ctx do
      link = link!(ctx.outsider, "2042", ctx.users.manages_everyone)

      response = run(build_conn(), ctx.users.manages_the_service, @remove, %{"id" => link.id})

      assert error_code(response) == "forbidden"

      assert employee_codes_read(build_conn(), ctx.users.manages_everyone, ctx.outsider) == [
               "2042"
             ]
    end
  end
end
