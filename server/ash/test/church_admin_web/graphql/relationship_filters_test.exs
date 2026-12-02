defmodule ChurchAdminWeb.Graphql.RelationshipFiltersTest do
  @moduledoc """
  Filters through relationships mean what master's Hasura filters meant. A
  to-many path asks whether some related row matches, so `not` over it is
  "no related row matches" and a null check needs a related row.
  """

  use ChurchAdminWeb.ConnCase, async: false

  alias ChurchAdmin.{Factory, FirebaseTokens}

  setup do
    admin = Factory.user!()
    Factory.permissions!(admin, ["approved", "readAllData", "writeAllData", "manageAllUsers"])

    {:ok, admin: admin}
  end

  defp run(conn, user, document, variables) do
    claims = user |> Factory.firebase_account!() |> FirebaseTokens.valid_claims()

    response =
      conn
      |> put_req_header("authorization", "Bearer " <> FirebaseTokens.unsigned(claims))
      |> post("/gql", %{"query" => document, "variables" => variables})
      |> json_response(200)

    refute Map.has_key?(response, "errors"), inspect(response["errors"])
    response["data"]
  end

  defp user_ids(conn, admin, filter) do
    document = """
    query($filter: UserFilterInput) {
      users(filter: $filter, first: 500) { count results { uid } }
    }
    """

    %{"users" => %{"count" => count, "results" => results}} =
      run(conn, admin, document, %{"filter" => filter})

    assert count == length(results)
    MapSet.new(results, & &1["uid"])
  end

  describe "a to-many path" do
    setup do
      service = Factory.service!()
      area = Factory.area!()

      area_and_service = Factory.user!()
      Factory.grant!(area_and_service, :area, area.id)
      Factory.grant!(area_and_service, :service, service.id)

      service_only = Factory.user!()
      Factory.grant!(service_only, :service, service.id)

      {:ok,
       area_and_service: area_and_service.uid,
       service_only: service_only.uid,
       without_grants: Factory.user!().uid}
    end

    test "under not, keeps only users with no grant on an area", ctx do
      ids =
        user_ids(ctx.conn, ctx.admin, %{
          "not" => [%{"scopeGrants" => %{"area" => %{"id" => %{"isNil" => false}}}}]
        })

      refute ctx.area_and_service in ids
      assert ctx.service_only in ids
      assert ctx.without_grants in ids
    end

    test "with a null check, needs a grant whose value is null", ctx do
      ids =
        user_ids(ctx.conn, ctx.admin, %{"scopeGrants" => %{"adminOnArea" => %{"isNil" => true}}})

      assert ctx.area_and_service in ids
      assert ctx.service_only in ids
      refute ctx.without_grants in ids
    end
  end

  describe "a phone that is not a number" do
    setup do
      family = Factory.family!()
      two_phones = Factory.person!(family_id: family.id)
      Factory.contact!(%{person_id: two_phones.id, phone: "+201000000001", is_main_phone: true})
      Factory.contact!(%{person_id: two_phones.id, phone: "+201000000002"})

      other = Factory.person!(family_id: family.id)
      Factory.contact!(%{person_id: other.id, phone: "+201000000003"})

      {:ok, family: family, two_phones: two_phones.id, other: other.id}
    end

    @not_the_second_phone %{
      "not" => [%{"searchablePhones" => %{"phone" => %{"eq" => "+201000000002"}}}]
    }

    test "leaves out a person who has it among other phones", ctx do
      document = """
      query($filter: PersonFilterInput) {
        persons(filter: $filter, first: 500) { count results { id } }
      }
      """

      %{"persons" => %{"results" => results}} =
        run(ctx.conn, ctx.admin, document, %{"filter" => @not_the_second_phone})

      ids = MapSet.new(results, & &1["id"])
      refute ctx.two_phones in ids
      assert ctx.other in ids
    end

    test "leaves them out of a relationship's filter too", ctx do
      document = """
      query($id: ID!, $filter: PersonFilterInput) {
        family(id: $id) { persons(filter: $filter) { id } }
      }
      """

      %{"family" => %{"persons" => persons}} =
        run(ctx.conn, ctx.admin, document, %{
          "id" => ctx.family.id,
          "filter" => @not_the_second_phone
        })

      assert Enum.map(persons, & &1["id"]) == [ctx.other]
    end
  end

  defp person_ids(conn, user, filter) do
    document = """
    query($filter: PersonFilterInput) {
      persons(filter: $filter, first: 500) { count results { id } }
    }
    """

    %{"persons" => %{"count" => count, "results" => results}} =
      run(conn, user, document, %{"filter" => filter})

    assert count == length(results)
    MapSet.new(results, & &1["id"])
  end

  describe "a to-one row the actor cannot read" do
    setup do
      service = Factory.service!()
      scoped = Factory.user!()
      Factory.permissions!(scoped, ["approved"])
      Factory.grant!(scoped, :service, service.id)

      family = Factory.family!()
      street_gone = Factory.street!(Factory.area!(), %{deleted_at: Factory.deleted_at()})
      Factory.address!(%{family_id: family.id, street_id: street_gone.id})
      on_street_gone = Factory.person!(family_id: family.id)
      Factory.in_service!(on_street_gone, service)

      area = Factory.area!()
      area_reader = Factory.user!()
      Factory.permissions!(area_reader, ["approved"])
      Factory.grant!(area_reader, :area, area.id)
      outside_family = Factory.family!(%{name: "family outside the area"})
      store = Factory.store!(%{admin_family_id: outside_family.id})
      Factory.address!(%{store_id: store.id, area_id: area.id})

      without_address = Factory.person!(family_id: Factory.family!().id)

      {:ok,
       scoped: scoped,
       street_gone: street_gone.id,
       on_street_gone: on_street_gone.id,
       without_address: without_address.id,
       area_reader: area_reader,
       store: store.id}
    end

    test "counts as missing: a soft-deleted street is no street", ctx do
      has_street = %{"address" => %{"street" => %{"id" => %{"isNil" => false}}}}

      refute ctx.on_street_gone in person_ids(ctx.conn, ctx.admin, has_street)
      assert ctx.on_street_gone in person_ids(ctx.conn, ctx.admin, %{"not" => [has_street]})
    end

    test "under not, a comparison keeps a person whose related row is missing or unreadable",
         ctx do
      on_street_gone = %{"address" => %{"street" => %{"id" => %{"eq" => ctx.street_gone}}}}
      persons = person_ids(ctx.conn, ctx.admin, %{"not" => [on_street_gone]})

      assert ctx.on_street_gone in persons
      assert ctx.without_address in persons
    end

    test "keeps a person in scope without calls among those whose last call has no recorder",
         ctx do
      filter = %{"not" => [%{"latestCall" => %{"user" => %{"uid" => %{"isNil" => false}}}}]}

      assert ctx.on_street_gone in person_ids(ctx.conn, ctx.scoped, filter)
    end

    test "never matches on the value of a related row the actor cannot read", ctx do
      document = """
      query($filter: StoreFilterInput) { stores(filter: $filter) { results { id } } }
      """

      filter = %{"adminFamily" => %{"name" => %{"eq" => "family outside the area"}}}

      store_ids = fn user ->
        %{"stores" => %{"results" => results}} =
          run(ctx.conn, user, document, %{"filter" => filter})

        Enum.map(results, & &1["id"])
      end

      assert store_ids.(ctx.area_reader) == []
      assert store_ids.(ctx.admin) == [ctx.store]
    end
  end
end
