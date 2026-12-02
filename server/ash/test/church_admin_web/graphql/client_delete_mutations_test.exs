defmodule ChurchAdminWeb.Graphql.ClientDeleteMutationsTest do
  use ChurchAdminWeb.ConnCase, async: false

  alias ChurchAdmin.Dev.Parity.ClientMutations
  alias ChurchAdmin.{Factory, FirebaseTokens, Repo}

  @repo_root Path.expand("../../../../..", __DIR__)

  setup do
    Repo.query!(
      "insert into auth.permissions (name) values ('deleteData') on conflict do nothing"
    )

    deleter = Factory.user!()

    Factory.permissions!(
      deleter,
      ~w(approved readAllData writeAllData deleteData recordAllAttendance recordAllServantsAttendance)
    )

    {:ok, deleter: deleter, documents: ClientMutations.from_checkout(@repo_root)}
  end

  defp run(ctx, user, folder_and_operation, variables) do
    {_folder, operation} = folder_and_operation

    token =
      user
      |> Factory.firebase_account!()
      |> FirebaseTokens.valid_claims()
      |> FirebaseTokens.unsigned()

    ctx.conn
    |> recycle()
    |> put_req_header("authorization", "Bearer " <> token)
    |> post("/gql", %{
      "query" => Map.fetch!(ctx.documents, folder_and_operation),
      "operationName" => operation,
      "variables" => variables
    })
    |> json_response(200)
  end

  defp assert_deleted_result(ctx, user \\ nil, folder_and_operation, id) do
    {_folder, operation} = folder_and_operation
    response = run(ctx, user || ctx.deleter, folder_and_operation, %{"id" => id})

    assert %{"data" => %{^operation => %{"result" => %{"id" => ^id}}}} = response
    refute Map.has_key?(response, "errors")
  end

  defp soft_deleted?(table, id) do
    %{rows: [[deleted_at]]} =
      Repo.query!("select deleted_at from #{table} where id = $1", [Ecto.UUID.dump!(id)])

    deleted_at != nil
  end

  test "deleteFamily answers the deleted family with its data check", ctx do
    family = Factory.family!()

    assert_deleted_result(ctx, {"families", "deleteFamily"}, family.id)
    assert soft_deleted?("public.families", family.id)
  end

  test "deleteService answers the deleted service", ctx do
    service = Factory.service!()

    assert_deleted_result(ctx, {"services", "deleteService"}, service.id)
    assert soft_deleted?("public.services", service.id)
  end

  test "deleteClass answers the deleted class", ctx do
    Factory.study_year!(1)
    class = Factory.class!(Factory.service!(), service_study_year: 1)

    assert_deleted_result(ctx, {"classes", "deleteClass"}, class.id)
    assert soft_deleted?("public.classes", class.id)
  end

  test "deleteGroup answers the deleted group", ctx do
    group = Factory.group!(Factory.service!())

    assert_deleted_result(ctx, {"groups", "deleteGroup"}, group.id)
    assert soft_deleted?("public.groups", group.id)
  end

  test "deleteArea answers the deleted area", ctx do
    area = Factory.area!()

    assert_deleted_result(ctx, {"areas", "deleteArea"}, area.id)
    assert soft_deleted?("public.areas", area.id)
  end

  test "deleteStreet answers the deleted street", ctx do
    street = Factory.street!(Factory.area!())

    assert_deleted_result(ctx, {"streets", "deleteStreet"}, street.id)
    assert soft_deleted?("public.streets", street.id)
  end

  test "deleteStore answers the deleted store", ctx do
    store = Factory.store!()

    assert_deleted_result(ctx, {"stores", "deleteStore"}, store.id)
    assert soft_deleted?("public.stores", store.id)
  end

  test "unmarkAttendance answers the removed record with who recorded it", ctx do
    service = Factory.service!()
    person = Factory.person!(family_id: Factory.family!().id)
    Factory.in_service!(person, service)
    meeting = Factory.meeting!(service_id: service.id)

    marked =
      run(ctx, ctx.deleter, {"meetings", "markAttendance"}, %{
        "input" => %{
          "meetingId" => meeting.id,
          "personId" => person.id,
          "datetime" => "2026-03-02T10:00:00Z"
        }
      })

    %{"id" => record_id} = marked["data"]["markAttendance"]["result"]

    assert_deleted_result(ctx, {"meetings", "unmarkAttendance"}, record_id)

    assert %{rows: [[0]]} =
             Repo.query!("select count(*) from history.attendance_history where id = $1", [
               Ecto.UUID.dump!(record_id)
             ])
  end

  test "a group editor holding deleteData gets the group it deleted", ctx do
    group = Factory.group!(Factory.service!())
    editor = Factory.user!()
    Factory.permissions!(editor, ~w(approved deleteData))
    Factory.grant!(editor, :group, group.id, edit?: true)

    assert_deleted_result(ctx, editor, {"groups", "deleteGroup"}, group.id)
    assert soft_deleted?("public.groups", group.id)
  end

  test "a service attendance recorder gets the record it removed", ctx do
    service = Factory.service!()
    person = Factory.person!(family_id: Factory.family!().id)
    Factory.in_service!(person, service)
    meeting = Factory.meeting!(service_id: service.id)
    recorder = Factory.user!()
    Factory.permissions!(recorder, ~w(approved))
    Factory.grant!(recorder, :service, service.id, record_persons?: true)

    marked =
      run(ctx, recorder, {"meetings", "markAttendance"}, %{
        "input" => %{
          "meetingId" => meeting.id,
          "personId" => person.id,
          "datetime" => "2026-03-02T10:00:00Z"
        }
      })

    %{"id" => record_id} = marked["data"]["markAttendance"]["result"]

    assert_deleted_result(ctx, recorder, {"meetings", "unmarkAttendance"}, record_id)
  end
end
