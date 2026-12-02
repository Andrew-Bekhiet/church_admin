defmodule ChurchAdmin.Dev.Parity.ValuesTest do
  use ExUnit.Case, async: true

  alias ChurchAdmin.Dev.Parity.Values

  test "a timestamp Hasura prints equals the DateTime Ash reads" do
    {:ok, ash, 0} = DateTime.from_iso8601("2026-03-01T09:00:00.100000Z")

    assert Values.normalize("2026-03-01T09:00:00.1+00:00") == Values.normalize(ash)
    assert Values.normalize("2026-03-01T11:00:00.1+02:00") == Values.normalize(ash)
  end

  test "a timestamp without zone, a date and a time compare as printed" do
    assert Values.normalize("2026-03-01T09:00:00") == Values.normalize(~N[2026-03-01 09:00:00])
    assert Values.normalize("2026-03-01") == Values.normalize(~D[2026-03-01])
    assert Values.normalize("09:30:00") == Values.normalize(~T[09:30:00])
  end

  test "Ash enum atoms equal Hasura's enum strings" do
    assert Values.normalize(:male) == Values.normalize("male")
  end

  test "decimals and floats with the same value are equal" do
    decimal = Decimal.new("1.50")

    assert Values.normalize(decimal) == Values.normalize(1.5)
  end

  test "a point equals its GeoJSON" do
    point = %Geo.Point{coordinates: {31.2, 30.0}, srid: 4326}
    geo_json = %{"type" => "Point", "coordinates" => [31.2, 30.0], "crs" => %{"x" => 1}}

    assert Values.normalize(point) == Values.normalize(geo_json)
  end

  test "maps and lists normalize their members, keys as strings" do
    assert Values.normalize(%{a: [:x, 1]}) == Values.normalize(%{"a" => ["x", 1]})
  end

  test "different values stay different" do
    refute Values.normalize("a") == Values.normalize("b")
    refute Values.normalize(nil) == Values.normalize("")
  end
end
