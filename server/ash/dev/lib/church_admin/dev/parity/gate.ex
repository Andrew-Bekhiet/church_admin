defmodule ChurchAdmin.Dev.Parity.Gate do
  @moduledoc """
  Rule 5 of the parity harness: judges the differences a run found against
  the expected-differences file (`dev/parity/expected_differences.exs`).

  An entry names a `rule` and any of `subject`, `kind`, `key` and `user`
  (a field it leaves out matches anything; `*` inside a value matches any run
  of characters; a list matches what any of its patterns matches), plus the `reason` and the Linear `issue` behind it. A run
  fails on a difference no entry explains and, when it covered every user and
  case of a rule, on an entry of that rule that explained nothing (stale).

  A run may pass `components:`, a function from a difference to the subjects
  it is built from (rule 3's and/or/not combinations). A difference no entry
  explains is explained by its components when at least one of them differs
  in the same run and an entry explains every one that does; the report says
  so in its detail. Such a difference never keeps an entry from going stale.

  Exit codes: 0 every difference explained, 1 differences or stale entries,
  2 the harness itself failed (`harness_failure_exit_code/0`).
  """

  alias ChurchAdmin.Dev.Parity.Difference

  @rules ~w(preservation read query write)
  @matched_fields [:subject, :kind, :key, :user]
  @entry_keys [:rule, :reason, :issue | @matched_fields]

  @type entry :: %{required(:rule) => String.t(), optional(atom()) => String.t()}
  @type verdict :: %{
          unexpected: [Difference.t()],
          explained: [Difference.t()],
          stale_entries: [entry()]
        }

  @spec rules() :: [String.t()]
  def rules, do: @rules

  @spec harness_failure_exit_code() :: 2
  def harness_failure_exit_code, do: 2

  @spec load_entries!(Path.t()) :: [entry()]
  def load_entries!(path) do
    {entries, _bindings} = Code.eval_file(path)

    case validate_entries(entries) do
      :ok -> entries
      {:error, problems} -> raise "#{path} is invalid:\n" <> Enum.join(problems, "\n")
    end
  end

  @spec validate_entries([entry()]) :: :ok | {:error, [String.t()]}
  def validate_entries(entries) do
    problems = entries |> Enum.with_index(1) |> Enum.flat_map(&entry_problems/1)
    if problems == [], do: :ok, else: {:error, problems}
  end

  @spec verdict([Difference.t()], [entry()],
          rules: [String.t()],
          full_run?: boolean(),
          components: (Difference.t() -> [String.t()])
        ) :: verdict()
  def verdict(differences, entries, opts) do
    rules = Keyword.fetch!(opts, :rules)
    judged = Enum.filter(differences, &(&1.rule in rules))
    {explained, unexplained} = Enum.split_with(judged, &explained_by_any?(&1, entries))

    {explained_by_components, unexpected} =
      explain_by_components(unexplained, judged, explained, Keyword.get(opts, :components))

    stale_entries =
      if Keyword.fetch!(opts, :full_run?) do
        Enum.filter(entries, &(&1.rule in rules and stale?(&1, explained)))
      else
        []
      end

    %{
      unexpected: unexpected,
      explained: explained ++ explained_by_components,
      stale_entries: stale_entries
    }
  end

  defp explain_by_components(unexpected, _judged, _explained, nil), do: {[], unexpected}

  defp explain_by_components(unexpected, judged, explained, components) do
    differing = Enum.group_by(judged, & &1.subject)
    explained = MapSet.new(explained)

    unexpected
    |> Enum.map(fn difference ->
      differing_components =
        difference |> components.() |> Enum.filter(&Map.has_key?(differing, &1))

      all_explained? =
        differing_components != [] and
          Enum.all?(differing_components, fn subject ->
            Enum.all?(Map.fetch!(differing, subject), &MapSet.member?(explained, &1))
          end)

      if all_explained?,
        do:
          {:explained,
           %{
             difference
             | detail:
                 "#{difference.detail} (explained by its components: " <>
                   "#{Enum.join(differing_components, "; ")})"
           }},
        else: {:unexpected, difference}
    end)
    |> Enum.split_with(&(elem(&1, 0) == :explained))
    |> then(fn {by_components, still_unexpected} ->
      {Enum.map(by_components, &elem(&1, 1)), Enum.map(still_unexpected, &elem(&1, 1))}
    end)
  end

  @spec exit_code(verdict()) :: 0 | 1
  def exit_code(%{unexpected: [], stale_entries: []}), do: 0
  def exit_code(_verdict), do: 1

  @doc """
  Writes every difference of the verdict to `csv_path` (with whether an entry
  explains it), prints a summary and the stale entries, and returns the exit
  code.
  """
  @spec report!(verdict(), Path.t()) :: 0 | 1
  def report!(verdict, csv_path) do
    rows =
      Enum.map(verdict.unexpected, &csv_row(&1, "unexpected")) ++
        Enum.map(verdict.explained, &csv_row(&1, "expected"))

    header = ~w(status rule subject kind key user detail)
    File.write!(csv_path, Enum.map_join([header | rows], "", &csv_line/1))

    IO.puts(
      "#{length(verdict.unexpected)} unexpected differences, " <>
        "#{length(verdict.explained)} expected, #{length(verdict.stale_entries)} stale entries " <>
        "(#{csv_path})"
    )

    for entry <- verdict.stale_entries do
      IO.puts("stale expected difference (explains nothing now): #{inspect(entry)}")
    end

    exit_code(verdict)
  end

  # Stale when the entry, or any single item of one of its pattern lists,
  # explains nothing the run found.
  defp stale?(entry, explained) do
    entry
    |> single_item_entries()
    |> Enum.any?(fn narrowed -> not Enum.any?(explained, &matches?(narrowed, &1)) end)
  end

  defp single_item_entries(entry) do
    narrowed =
      for field <- @matched_fields,
          patterns = Map.get(entry, field),
          is_list(patterns),
          pattern <- patterns,
          do: Map.put(entry, field, pattern)

    [entry | narrowed]
  end

  defp explained_by_any?(difference, entries), do: Enum.any?(entries, &matches?(&1, difference))

  defp matches?(entry, %Difference{} = difference) do
    entry.rule == difference.rule and
      Enum.all?(@matched_fields, fn field ->
        case Map.fetch(entry, field) do
          {:ok, pattern} -> glob_match?(pattern, Map.fetch!(difference, field))
          :error -> true
        end
      end)
  end

  defp glob_match?(patterns, value) when is_list(patterns),
    do: Enum.any?(patterns, &glob_match?(&1, value))

  defp glob_match?(pattern, value) do
    regex =
      pattern
      |> String.split("*")
      |> Enum.map_join(".*", &Regex.escape/1)

    Regex.match?(~r/\A#{regex}\z/s, to_string(value))
  end

  defp entry_problems({entry, position}) do
    unknown_keys = Map.keys(entry) -- @entry_keys

    [
      unless(unknown_keys == [],
        do: "entry #{position}: unknown keys #{inspect(unknown_keys)}"
      ),
      unless(Enum.any?(@matched_fields, &Map.has_key?(entry, &1)),
        do: "entry #{position}: needs at least one matcher (subject, kind, key or user)"
      ),
      unless(entry[:rule] in @rules,
        do: "entry #{position}: rule #{inspect(entry[:rule])} is not one of #{inspect(@rules)}"
      ),
      if(blank?(entry[:reason]), do: "entry #{position}: needs a reason"),
      unless(issue_reference?(entry[:issue]),
        do: "entry #{position}: needs an issue reference such as ENG-266"
      )
    ]
    |> Enum.reject(&is_nil/1)
  end

  defp blank?(value), do: not is_binary(value) or String.trim(value) == ""

  defp issue_reference?(issue) when is_binary(issue), do: Regex.match?(~r/\A[A-Z]+-\d+\z/, issue)
  defp issue_reference?(_issue), do: false

  defp csv_row(difference, status) do
    [
      status,
      difference.rule,
      difference.subject,
      difference.kind,
      difference.key,
      difference.user,
      difference.detail
    ]
  end

  defp csv_line(fields), do: Enum.map_join(fields, ",", &csv_field/1) <> "\n"

  defp csv_field(value) do
    value = to_string(value)

    if String.contains?(value, [",", "\"", "\n"]),
      do: ~s("#{String.replace(value, "\"", "\"\"")}"),
      else: value
  end
end
