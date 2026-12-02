defmodule ChurchAdmin.Dev.Parity.PreservationTest do
  use ExUnit.Case, async: true

  alias ChurchAdmin.Dev.Parity.{Difference, Preservation}

  @snapshot %{
    "public.persons" => %{"rows" => 2, "columns" => %{"id" => "a", "name" => "b"}},
    "public.dropped" => %{"rows" => 1, "columns" => %{"id" => "c"}}
  }

  defp kinds(differences), do: Enum.map(differences, &{&1.subject, &1.kind, &1.key})

  test "an untouched database preserves everything" do
    assert Preservation.compare(@snapshot, @snapshot) == []
  end

  test "reports dropped and added tables" do
    migrated = @snapshot |> Map.delete("public.dropped") |> Map.put("public.oban_jobs", %{})

    assert kinds(Preservation.compare(@snapshot, migrated)) == [
             {"public.dropped", "table_dropped", ""},
             {"public.oban_jobs", "table_added", ""}
           ]
  end

  test "reports a changed row count with both counts" do
    migrated = put_in(@snapshot, ["public.persons", "rows"], 3)

    assert [%Difference{kind: "row_count_differs", detail: "before=2 after=3"}] =
             Preservation.compare(@snapshot, migrated)
  end

  test "reports dropped, added and changed columns" do
    migrated =
      put_in(@snapshot, ["public.persons", "columns"], %{"id" => "a", "name" => "x", "new" => "y"})

    assert kinds(Preservation.compare(@snapshot, migrated)) == [
             {"public.persons", "column_values_differ", "name"},
             {"public.persons", "column_added", "new"}
           ]

    dropped = put_in(@snapshot, ["public.persons", "columns"], %{"id" => "a"})

    assert kinds(Preservation.compare(@snapshot, dropped)) == [
             {"public.persons", "column_dropped", "name"}
           ]
  end

  describe "rows" do
    @before %{
      "public.persons" => %{
        "rows" => 2,
        "columns" => %{"id" => "a", "name" => "b", "gone" => "g"},
        "column_order" => ["id", "name", "gone"],
        "row_checksum" => "all",
        "row_checksum_without" => %{"id" => "no-id", "name" => "no-name", "gone" => "no-gone"}
      }
    }

    defp after_with(row_checksum, columns \\ %{"id" => "a", "name" => "b", "gone" => "g"}),
      do: %{
        "public.persons" => %{
          "rows" => 2,
          "columns" => columns,
          "row_checksum_over_snapshot" => row_checksum
        }
      }

    test "values moved between rows are caught although every column keeps its values" do
      assert kinds(Preservation.compare(@before, after_with("moved"))) == [
               {"public.persons", "rows_differ", ""}
             ]

      assert Preservation.compare(@before, after_with("all")) == []
    end

    test "rows are compared without the one column a migration dropped" do
      columns = %{"id" => "a", "name" => "b"}

      assert kinds(Preservation.compare(@before, after_with("no-gone", columns))) == [
               {"public.persons", "column_dropped", "gone"}
             ]

      assert {"public.persons", "rows_differ", ""} in kinds(
               Preservation.compare(@before, after_with("changed", columns))
             )
    end

    test "rows of a table that lost two columns cannot be compared, which is a difference" do
      assert {"public.persons", "rows_not_comparable", ""} in kinds(
               Preservation.compare(@before, after_with("x", %{"id" => "a"}))
             )
    end
  end

  test "every difference belongs to the preservation rule" do
    migrated = Map.delete(@snapshot, "public.dropped")

    assert [%Difference{rule: "preservation"}] = Preservation.compare(@snapshot, migrated)
  end
end
