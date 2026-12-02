defmodule ChurchAdminWeb.Graphql.AddressAndDataCheckSortsTest do
  @moduledoc """
  Persons, families and stores sort by every field of their address, and
  persons and families by every field of their data check, as master's
  `order_by: {address: {…}}` and `{dataCheck: {…}}` did. Each sort is checked
  against the related values the same query reads, nulls last.
  """

  use ChurchAdminWeb.ConnCase, async: false

  alias ChurchAdmin.{Factory, FirebaseTokens}

  @address """
  address {
    houseCode substreetName specialLandmark storeyNumber apartmentNumber
    family { name } store { name }
  }
  """

  @data_check "dataCheck { completenessPercent isComplete familyCheck addressCheck }"

  @address_sorts [
    {"ADDRESS_HOUSE_CODE", ["address", "houseCode"]},
    {"ADDRESS_SUBSTREET_NAME", ["address", "substreetName"]},
    {"ADDRESS_SPECIAL_LANDMARK", ["address", "specialLandmark"]},
    {"ADDRESS_STOREY_NUMBER", ["address", "storeyNumber"]},
    {"ADDRESS_APARTMENT_NUMBER", ["address", "apartmentNumber"]},
    {"ADDRESS_FAMILY_NAME", ["address", "family", "name"]},
    {"ADDRESS_STORE_NAME", ["address", "store", "name"]}
  ]

  @data_check_sorts [
    {"DATA_CHECK_COMPLETENESS_PERCENT", ["dataCheck", "completenessPercent"]},
    {"DATA_CHECK_IS_COMPLETE", ["dataCheck", "isComplete"]},
    {"DATA_CHECK_FAMILY_CHECK", ["dataCheck", "familyCheck"]},
    {"DATA_CHECK_ADDRESS_CHECK", ["dataCheck", "addressCheck"]}
  ]

  setup do
    admin = Factory.user!()
    Factory.permissions!(admin, ["approved", "readAllData"])

    area = Factory.area!()
    street = Factory.street!(area)
    admin_type = Factory.person_type!(%{is_family_admin: true})
    member_type = Factory.person_type!(%{is_family_admin: false})

    for {letter, number} <- [{"b", 2}, {"a", 1}, {"c", 3}] do
      family = Factory.family!(%{name: "family #{letter}"})
      store = Factory.store!(%{name: "store #{letter}"})
      complete? = number == 3

      address = %{
        house_code: "#{number}",
        substreet_name: "side #{letter}",
        special_landmark: "landmark #{letter}",
        storey_number: number,
        apartment_number: number,
        geolocation: %Geo.Point{coordinates: {31.0 + number, 30.0}, srid: 4326},
        area_id: if(complete?, do: area.id),
        street_id: if(complete?, do: street.id)
      }

      address |> Map.put(:family_id, family.id) |> Factory.address!()
      address |> Map.put(:store_id, store.id) |> Factory.address!()
      Factory.person!(family_id: family.id, person_type_id: if(complete?, do: admin_type.id))

      if complete?,
        do: Factory.person!(family_id: family.id, person_type_id: member_type.id)
    end

    Factory.person!()

    {:ok, admin: admin}
  end

  defp sorted(conn, admin, root, field, selection) do
    claims = admin |> Factory.firebase_account!() |> FirebaseTokens.valid_claims()

    response =
      conn
      |> put_req_header("authorization", "Bearer " <> FirebaseTokens.unsigned(claims))
      |> post("/gql", %{
        "query" =>
          "{ rows: #{root}(sort: [{field: #{field}, order: ASC_NULLS_LAST}]) " <>
            "{ results { id #{selection} } } }"
      })
      |> json_response(200)

    refute Map.has_key?(response, "errors"), "#{root} #{field}: #{inspect(response["errors"])}"
    response["data"]["rows"]["results"]
  end

  defp assert_sorted_by(rows, path, label) do
    values = Enum.map(rows, &get_in(&1, path))
    {present, missing} = Enum.split_while(values, &(not is_nil(&1)))

    assert Enum.all?(missing, &is_nil/1), "#{label}: nulls are not last in #{inspect(values)}"
    assert length(Enum.uniq(present)) >= 2, "#{label}: too few distinct values #{inspect(values)}"
    assert present == Enum.sort(present), "#{label}: #{inspect(values)}"
  end

  for root <- ~w(persons families stores), {field, path} <- @address_sorts do
    @root root
    @field field
    @path path

    if not (root == "stores" and field == "ADDRESS_FAMILY_NAME") and
         not (root != "stores" and field == "ADDRESS_STORE_NAME") do
      test "#{root} sort by #{field}", %{conn: conn, admin: admin} do
        conn
        |> sorted(admin, @root, @field, @address)
        |> assert_sorted_by(@path, "#{@root} #{@field}")
      end
    end
  end

  for root <- ~w(persons families), {field, path} <- @data_check_sorts do
    @root root
    @field field
    @path path

    test "#{root} sort by #{field}", %{conn: conn, admin: admin} do
      conn
      |> sorted(admin, @root, @field, @data_check)
      |> assert_sorted_by(@path, "#{@root} #{@field}")
    end
  end

  for root <- ~w(persons families stores) do
    @root root

    test "#{root} sort by ADDRESS_GEOLOCATION as the addresses do", %{conn: conn, admin: admin} do
      owner = if @root == "stores", do: "storeId", else: "familyId"

      by_geolocation =
        conn
        |> sorted(admin, "addresses", "GEOLOCATION", owner)
        |> Enum.map(& &1[owner])

      owners =
        conn
        |> sorted(admin, @root, "ADDRESS_GEOLOCATION", "address { #{owner} }")
        |> Enum.map(&get_in(&1, ["address", owner]))
        |> Enum.reject(&is_nil/1)
        |> Enum.dedup()

      assert owners == Enum.filter(by_geolocation, &(&1 in owners))
      assert length(owners) == 3
    end
  end
end
