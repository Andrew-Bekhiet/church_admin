defmodule ChurchAdmin.Dev.Parity.GateTest do
  use ExUnit.Case, async: true

  alias ChurchAdmin.Dev.Parity.{Difference, Gate}

  defp difference(fields) do
    struct!(
      Difference,
      Map.merge(
        %{rule: "read", subject: "persons", kind: "missing_in_ash", key: "p1", user: "u1"},
        Map.new(fields)
      )
    )
  end

  defp entry(fields) do
    Map.merge(
      %{
        rule: "read",
        subject: "persons",
        kind: "missing_in_ash",
        reason: "why",
        issue: "ENG-266"
      },
      Map.new(fields)
    )
  end

  describe "verdict/3" do
    test "a run without differences passes" do
      verdict = Gate.verdict([], [], rules: ["read"], full_run?: true)

      assert verdict.unexpected == []
      assert verdict.stale_entries == []
      assert Gate.exit_code(verdict) == 0
    end

    test "a difference no entry explains fails the run" do
      unexplained = difference(kind: "extra_in_ash")

      verdict = Gate.verdict([unexplained], [entry([])], rules: ["read"], full_run?: false)

      assert verdict.unexpected == [unexplained]
      assert Gate.exit_code(verdict) == 1
    end

    test "an entry explains every difference its fields match, with * matching anything" do
      first = difference(key: "p1", user: "u1")
      second = difference(key: "p2", user: "u2")

      verdict =
        Gate.verdict([first, second], [entry(key: "*", user: "*")],
          rules: ["read"],
          full_run?: true
        )

      assert verdict.unexpected == []
      assert verdict.explained == [first, second]
      assert Gate.exit_code(verdict) == 0
    end

    test "a * inside a field matches any run of characters" do
      matched = difference(subject: "persons.lastEdit")
      other = difference(subject: "families.lastEdit")

      verdict =
        Gate.verdict([matched, other], [entry(subject: "persons.*")],
          rules: ["read"],
          full_run?: false
        )

      assert verdict.unexpected == [other]
    end

    test "a list of patterns matches a value any of them matches" do
      areas = difference(subject: "areas")
      streets = difference(subject: "streets")
      persons = difference(subject: "persons")

      verdict =
        Gate.verdict([areas, streets, persons], [entry(subject: ["areas", "str*"])],
          rules: ["read"],
          full_run?: false
        )

      assert verdict.unexpected == [persons]
    end

    test "an entry that matched nothing in a full run of its rule is stale" do
      stale = entry(subject: "families")

      verdict = Gate.verdict([], [stale], rules: ["read"], full_run?: true)

      assert verdict.stale_entries == [stale]
      assert Gate.exit_code(verdict) == 1
    end

    test "a list item that matched nothing makes its entry stale" do
      areas = difference(subject: "areas")
      entry = entry(subject: ["areas", "streets"])

      verdict = Gate.verdict([areas], [entry], rules: ["read"], full_run?: true)

      assert verdict.unexpected == []
      assert [%{subject: ["areas", "streets"]}] = verdict.stale_entries
    end

    test "entries are not stale in a partial run or for a rule that did not run" do
      partial = Gate.verdict([], [entry([])], rules: ["read"], full_run?: false)
      other_rule = Gate.verdict([], [entry(rule: "write")], rules: ["read"], full_run?: true)

      assert partial.stale_entries == []
      assert other_rule.stale_entries == []
    end

    test "differences of rules that did not run are not judged" do
      verdict =
        Gate.verdict([difference(rule: "write")], [], rules: ["read"], full_run?: true)

      assert verdict.unexpected == []
    end
  end

  describe "verdict/3 with components" do
    defp query_difference(subject),
      do: %Difference{rule: "query", subject: subject, kind: "rows_differ", key: "Person"}

    defp components_of("combination of " <> pair), do: String.split(pair, " and ")
    defp components_of(_plain_case), do: []

    defp judge(differences, entries),
      do:
        Gate.verdict(differences, entries,
          rules: ["query"],
          full_run?: true,
          components: &components_of(&1.subject)
        )

    @expected_a %{rule: "query", subject: "a", reason: "why", issue: "ENG-266"}

    test "a combination whose differing components all have an entry is explained by them" do
      combination = query_difference("combination of a and b")

      verdict = judge([query_difference("a"), combination], [@expected_a])

      assert verdict.unexpected == []
      assert [_a, explained_combination] = verdict.explained
      assert explained_combination.subject == combination.subject
      assert explained_combination.detail =~ "explained by its components: a"
      assert verdict.stale_entries == []
    end

    test "a combination with a differing component no entry explains stays unexpected" do
      combination = query_difference("combination of a and b")

      verdict =
        judge([query_difference("a"), query_difference("b"), combination], [@expected_a])

      assert Enum.map(verdict.unexpected, & &1.subject) == ["b", combination.subject]
    end

    test "a combination whose components agree alone stays unexpected" do
      combination = query_difference("combination of c and d")

      verdict = judge([query_difference("a"), combination], [@expected_a])

      assert verdict.unexpected == [combination]
    end
  end

  describe "validate_entries/1" do
    test "accepts entries with a reason and an issue" do
      assert Gate.validate_entries([entry([])]) == :ok
    end

    test "rejects an entry without a reason or an issue reference" do
      assert {:error, [_ | _]} = Gate.validate_entries([entry(reason: "")])
      assert {:error, [_ | _]} = Gate.validate_entries([entry(issue: nil)])
      assert {:error, [_ | _]} = Gate.validate_entries([entry(issue: "soon")])
    end

    test "rejects an entry with a key the gate does not know" do
      assert {:error, [message]} = Gate.validate_entries([entry(keys: "p1")])
      assert message =~ "keys"
    end

    test "rejects an entry that matches every difference of its rule" do
      assert {:error, [message]} =
               Gate.validate_entries([%{rule: "read", reason: "why", issue: "ENG-266"}])

      assert message =~ "matcher"
    end

    test "rejects an entry naming an unknown rule" do
      assert {:error, [message]} = Gate.validate_entries([entry(rule: "reads")])
      assert message =~ "reads"
    end
  end
end
