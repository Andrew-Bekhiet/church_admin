defmodule ChurchAdminWeb.Graphql.SchemaRecompilesTest do
  use ExUnit.Case, async: false

  import ExUnit.CaptureIO

  @schema_source "lib/church_admin_web/graphql_schema.ex"

  defp modules_the_schema_builds_from do
    for domain <- Application.fetch_env!(:church_admin, :ash_domains),
        module <- [domain | Ash.Domain.Info.resources(domain)],
        do: module
  end

  defp source_of(module),
    do: module.module_info(:compile)[:source] |> to_string() |> Path.relative_to(File.cwd!())

  test "the schema depends at compile time on every domain and resource it builds from" do
    graph =
      capture_io(fn ->
        Mix.Task.rerun(
          "xref",
          ~w(graph --source #{@schema_source} --label compile --format plain)
        )
      end)

    direct_compile_dependencies =
      for [source] <- Regex.scan(~r/^[|`]-- (\S+) \(compile\)$/m, graph, capture: :all_but_first),
          into: MapSet.new(),
          do: source

    missing =
      modules_the_schema_builds_from()
      |> Enum.map(&source_of/1)
      |> Enum.reject(&MapSet.member?(direct_compile_dependencies, &1))
      |> Enum.uniq()

    assert missing == [],
           "#{@schema_source} would keep a stale schema after a change in #{inspect(missing)}"
  end
end
