defmodule ChurchAdmin.Dev.Parity.HasuraFilterShapeTest do
  use ExUnit.Case, async: true

  alias ChurchAdmin.Dev.Parity.HasuraFilterShape

  @schema %{
    input_fields: %{
      "PersonsBoolExp" => %{
        "_and" => nil,
        "_not" => "PersonsBoolExp",
        "workStatus" => "StringComparisonExp",
        "name" => "StringComparisonExp",
        "dataCheck" => "DataChecksBoolExp",
        "hobbies" => "PersonsHobbiesBoolExp",
        "address" => "AddressesBoolExp",
        "lastEdit" => "HistoryLatestEditsBoolExp"
      },
      "DataChecksBoolExp" => %{"userOverride" => "BooleanComparisonExp"},
      "PersonsHobbiesBoolExp" => %{"hobby" => "HobbiesBoolExp"},
      "HobbiesBoolExp" => %{"id" => "UuidComparisonExp"},
      "AddressesBoolExp" => %{
        "houseCode" => "StringComparisonExp",
        "street" => "StreetsBoolExp"
      },
      "StreetsBoolExp" => %{"id" => "UuidComparisonExp"},
      "HistoryLatestEditsBoolExp" => %{"time" => "TimestamptzComparisonExp"}
    },
    to_many: MapSet.new([{"PersonsBoolExp", "hobbies"}])
  }

  defp facts(where), do: HasuraFilterShape.facts(where, "PersonsBoolExp", @schema)

  test "an empty comparison on a column, at the root or through a relationship" do
    assert facts([%{"_and" => [%{"workStatus" => %{}}]}]) == ["empty comparison on a column"]
    assert facts([%{"dataCheck" => %{"userOverride" => %{}}}]) == ["empty comparison on a column"]
  end

  test "an empty relationship filter is an existence check, not an empty comparison" do
    assert facts([%{"dataCheck" => %{}}]) == []
    assert facts([%{"hobbies" => %{"hobby" => %{}}}]) == []
  end

  test "a not-in or not-ilike below a to-many relationship" do
    assert facts([%{"hobbies" => %{"hobby" => %{"id" => %{"_nin" => ["h1"]}}}}]) ==
             ["negated inside a to-many relationship"]
  end

  test "a not-in or not-ilike below to-one relationships only" do
    assert facts([%{"address" => %{"street" => %{"id" => %{"_nin" => ["s1"]}}}}]) ==
             ["negated inside to-one relationships"]

    assert facts([%{"address" => %{"houseCode" => %{"_nilike" => "%x%"}}}]) ==
             ["negated inside to-one relationships"]
  end

  test "a negated comparison on the root's own column is neither" do
    assert facts([%{"name" => %{"_nilike" => "%x%"}}]) == []
  end

  test "a date-only bound on a timestamp column" do
    where = [
      %{
        "_and" => [
          %{"lastEdit" => %{"time" => %{"_gte" => "2026-09-20"}}},
          %{"lastEdit" => %{"time" => %{"_lte" => "2026-10-20"}}}
        ]
      }
    ]

    assert facts(where) == ["date-only bound on a timestamp"]
    assert facts([%{"lastEdit" => %{"time" => %{"_gte" => "2026-09-20T00:00:00Z"}}}]) == []
  end

  test "walks _not and reports each fact once" do
    where = [
      %{"_not" => %{"workStatus" => %{}}},
      %{"dataCheck" => %{"userOverride" => %{}}}
    ]

    assert facts(where) == ["empty comparison on a column"]
  end

  test "reads bool_exp fields and to-many relationships from Hasura's introspection" do
    named = fn name -> %{"kind" => "INPUT_OBJECT", "name" => name, "ofType" => nil} end
    list = %{"kind" => "NON_NULL", "name" => nil, "ofType" => %{"kind" => "LIST", "name" => nil}}

    types = [
      %{
        "name" => "PersonsBoolExp",
        "fields" => nil,
        "inputFields" => [
          %{"name" => "hobbies", "type" => named.("PersonsHobbiesBoolExp")},
          %{"name" => "address", "type" => named.("AddressesBoolExp")}
        ]
      },
      %{
        "name" => "Persons",
        "inputFields" => nil,
        "fields" => [
          %{"name" => "hobbies", "type" => list},
          %{"name" => "address", "type" => %{"kind" => "OBJECT", "name" => "Addresses"}}
        ]
      }
    ]

    assert HasuraFilterShape.schema_from_introspection(types) == %{
             input_fields: %{
               "PersonsBoolExp" => %{
                 "hobbies" => "PersonsHobbiesBoolExp",
                 "address" => "AddressesBoolExp"
               }
             },
             to_many: MapSet.new([{"PersonsBoolExp", "hobbies"}])
           }
  end
end
