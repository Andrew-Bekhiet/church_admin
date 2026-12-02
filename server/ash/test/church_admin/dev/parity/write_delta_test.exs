defmodule ChurchAdmin.Dev.Parity.WriteDeltaTest do
  use ExUnit.Case, async: true

  alias ChurchAdmin.Dev.Parity.WriteDelta

  @since ~U[2026-12-02 10:00:00Z]
  @until ~U[2026-12-02 10:01:00Z]
  @keys %{"public.persons" => ["id"], "history.edit_history" => ["audit_id"]}

  defp change(table, op, old, new), do: %{table: table, op: op, old: old, new: new}

  defp delta(changes, columns \\ :all),
    do:
      changes
      |> WriteDelta.net(@keys)
      |> WriteDelta.normalize(since: @since, until: @until, columns: columns)

  test "a row updated twice nets to its first and last image" do
    changes = [
      change("public.persons", "UPDATE", %{"id" => "p1", "name" => "a"}, %{
        "id" => "p1",
        "name" => "b"
      }),
      change("public.persons", "UPDATE", %{"id" => "p1", "name" => "b"}, %{
        "id" => "p1",
        "name" => "c"
      })
    ]

    assert [%{table: "public.persons", change: "updated", key: "p1", row: %{"name" => "c"}}] =
             delta(changes)
  end

  test "a row inserted and deleted again, or updated back, leaves nothing" do
    changes = [
      change("public.persons", "INSERT", nil, %{"id" => "p9", "name" => "x"}),
      change("public.persons", "DELETE", %{"id" => "p9", "name" => "x"}, nil),
      change("public.persons", "UPDATE", %{"id" => "p1", "name" => "a"}, %{
        "id" => "p1",
        "name" => "b"
      }),
      change("public.persons", "UPDATE", %{"id" => "p1", "name" => "b"}, %{
        "id" => "p1",
        "name" => "a"
      })
    ]

    assert delta(changes) == []
  end

  test "generated keys and fresh timestamps compare equal across the twins" do
    hasura = [
      change("history.edit_history", "INSERT", nil, %{
        "audit_id" => "4b9c-v4",
        "record_id" => "p1",
        "time" => "2026-12-02T10:00:01.5+00:00",
        "recorded_by" => "u1"
      })
    ]

    ash = [
      change("history.edit_history", "INSERT", nil, %{
        "audit_id" => "0193-v7",
        "record_id" => "p1",
        "time" => "2026-12-02T10:00:02.25+00:00",
        "recorded_by" => "u1"
      })
    ]

    assert delta(hasura) == delta(ash)
  end

  test "a generated key referenced by another inserted row maps to the same placeholder" do
    rows = fn person_id ->
      [
        change("public.persons", "INSERT", nil, %{"id" => person_id, "name" => "n"}),
        change("history.edit_history", "INSERT", nil, %{
          "audit_id" => person_id <> "-audit",
          "record_id" => person_id,
          "time" => "2026-12-02T10:00:01+00:00",
          "recorded_by" => "u1"
        })
      ]
    end

    assert delta(rows.("aaaa")) == delta(rows.("bbbb"))

    [_edit, person] = delta(rows.("aaaa"))
    [edit, _person] = delta(rows.("aaaa"))
    assert edit.row["record_id"] == person.key
  end

  test "an old timestamp and a different value stay visible" do
    old = [
      change("public.persons", "UPDATE", %{"id" => "p1", "seen" => "x"}, %{
        "id" => "p1",
        "seen" => "2020-01-01T00:00:00+00:00"
      })
    ]

    assert [%{row: %{"seen" => "2020-01-01T00:00:00+00:00"}}] = delta(old)
  end

  test "a timestamp later than the probe stays visible" do
    later = [
      change("public.persons", "UPDATE", %{"id" => "p1", "seen" => "x"}, %{
        "id" => "p1",
        "seen" => "2030-01-01T00:00:00+00:00"
      })
    ]

    assert [%{row: %{"seen" => "2030-01-01T00:00:00+00:00"}}] = delta(later)
  end

  test "only the columns both twins have are compared" do
    changes = [
      change("public.persons", "UPDATE", %{"id" => "p1", "name" => "a", "gone" => 1}, %{
        "id" => "p1",
        "name" => "b",
        "gone" => 2
      })
    ]

    assert [%{row: row}] = delta(changes, %{"public.persons" => ["id", "name"]})
    assert row == %{"id" => "p1", "name" => "b"}
  end

  describe "compare/2" do
    test "names rows only one twin wrote and rows that differ" do
      hasura = [
        %{table: "public.persons", change: "updated", key: "p1", row: %{"name" => "b"}},
        %{table: "public.cache", change: "inserted", key: "c1", row: %{}}
      ]

      ash = [
        %{table: "public.persons", change: "updated", key: "p1", row: %{"name" => "c"}},
        %{table: "public.oban_jobs", change: "inserted", key: "new:1", row: %{}}
      ]

      assert [
               {"row_only_in_hasura", "public.cache|c1"},
               {"row_only_in_ash", "public.oban_jobs|new:1"},
               {"row_differs", "public.persons|p1"}
             ] =
               hasura
               |> WriteDelta.compare(ash)
               |> Enum.map(&{&1.kind, &1.key})
               |> Enum.sort_by(&elem(&1, 1))
    end
  end
end
