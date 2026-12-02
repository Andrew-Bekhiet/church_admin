# Rule 1, data preserved. Against the configured database (twin B, or
# production on flip day):
#
#   mix run --no-start dev/parity/preservation.exs manifest BEFORE.json
#   ... adopt and migrate ...
#   mix run --no-start dev/parity/preservation.exs compare BEFORE.json OUT.csv
#
# `compare` judges the differences with dev/parity/expected_differences.exs and
# exits 0 (all explained), 1 (unexplained or stale) or 2 (harness failure).

alias ChurchAdmin.Dev.Parity.{Gate, Preservation}

try do
  Logger.configure(level: :warning)
  {:ok, _apps} = Application.ensure_all_started([:postgrex, :ecto_sql])
  {:ok, _repo} = ChurchAdmin.Repo.start_link()

  case System.argv() do
    ["manifest", out] ->
      File.write!(
        out,
        ChurchAdmin.Repo |> Preservation.manifest!() |> Jason.encode!(pretty: true)
      )

      IO.puts("wrote the manifest of #{ChurchAdmin.Repo.config()[:database]} to #{out}")

    ["compare", before, out] ->
      snapshot = before |> File.read!() |> Jason.decode!()
      migrated = Preservation.manifest!(ChurchAdmin.Repo, snapshot)
      differences = Preservation.compare(snapshot, migrated)
      entries = __DIR__ |> Path.join("expected_differences.exs") |> Gate.load_entries!()

      differences
      |> Gate.verdict(entries, rules: ["preservation"], full_run?: true)
      |> Gate.report!(out)
      |> System.halt()

    _other ->
      IO.puts(:stderr, "usage: preservation.exs manifest OUT.json | compare BEFORE.json OUT.csv")
      System.halt(64)
  end
rescue
  error ->
    IO.puts(:stderr, Exception.format(:error, error, __STACKTRACE__))
    System.halt(Gate.harness_failure_exit_code())
end
