# Rule 3, query parity: every advanced-query case dev/parity/export_query_cases.sh
# wrote (each client's own translation of the same query) runs on both twins
# as one actor: master's Hasura with role `user` on twin A, the branch's
# AshGraphql list query (run in-process with the actor) on twin B. Pages are
# a third of the result or smaller, so a result of three or more rows spans
# at least three pages; Hasura pages by offset under master's order plus the
# key (master's client appends it), Ash by keyset. The ordered ids of every
# page must match. Cases only one client offers are differences too. Run
# through dev/parity/check.sh query; the configured database is twin B:
#
#   mix run --no-start dev/parity/query_parity.exs --hasura-url URL \
#     --admin-secret S --cases-dir DIR --out OUT.csv [--uid UID] [--case TEXT]...
#
# --uid defaults to the first approved user holding readAllData. Only a run
# without --case fails on stale expected differences. Exits 0, 1 or 2.

defmodule ChurchAdmin.Parity.QueryParity do
  alias ChurchAdmin.Authz.ActorLoader
  alias ChurchAdmin.Dev.Parity.{Difference, Gate}

  # Client type name => {Hasura root field, Ash list query}.
  @roots %{
    "Person" => {"persons", "persons"},
    "Family" => {"families", "families"},
    "Service" => {"services", "services"},
    "Class" => {"classes", "classes"},
    "Group" => {"groups", "groups"},
    "Area" => {"areas", "areas"},
    "Street" => {"streets", "streets"},
    "Store" => {"stores", "stores"},
    "Meeting" => {"historyMeetings", "meetings"},
    "User" => {"authUsersData", "users"},
    "Church" => {"churches", "churches"},
    "College" => {"colleges", "colleges"},
    "District" => {"districts", "districts"},
    "Father" => {"fathers", "fathers"},
    "Hobby" => {"hobbies", "hobbies"},
    "Job" => {"jobs", "jobs"},
    "PersonState" => {"personStates", "personStates"},
    "PersonType" => {"personTypes", "personTypes"},
    "Qualification" => {"qualifications", "qualifications"},
    "School" => {"schools", "schools"},
    "ShammasLevel" => {"shammasLevels", "shammasLevels"},
    "StudyYear" => {"studyYears", "studyYears"},
    "Tag" => {"tags", "tags"}
  }

  @keys %{"User" => {"uid", "id"}, "StudyYear" => {"order", "id"}}

  def run(argv) do
    {opts, _rest} =
      OptionParser.parse!(argv,
        strict: [
          hasura_url: :string,
          admin_secret: :string,
          cases_dir: :string,
          out: :string,
          uid: :string,
          case: :keep
        ]
      )

    hasura = %{
      url: Keyword.fetch!(opts, :hasura_url),
      secret: Keyword.fetch!(opts, :admin_secret)
    }

    uid = Keyword.get_lazy(opts, :uid, &default_uid/0)
    actor = ActorLoader.load(uid)
    requested = Keyword.get_values(opts, :case)
    cases_dir = Keyword.fetch!(opts, :cases_dir)

    master = read_cases(Path.join(cases_dir, "query-cases-master.jsonl"))
    branch = read_cases(Path.join(cases_dir, "query-cases-branch.jsonl"))

    selected? = fn description ->
      requested == [] or Enum.any?(requested, &String.contains?(description, &1))
    end

    one_sided =
      for(
        {description, entry} <- master,
        selected?.(description),
        not Map.has_key?(branch, description),
        do: one_side(entry, "case_only_in_master")
      ) ++
        for {description, entry} <- branch,
            selected?.(description),
            not Map.has_key?(master, description),
            do: one_side(entry, "case_only_in_branch")

    hasura_types = hasura_argument_types(hasura, uid)
    ash_types = ash_argument_types()

    shared =
      for {description, master_case} <- master,
          selected?.(description),
          branch_case = Map.get(branch, description),
          branch_case != nil,
          do: {master_case, branch_case}

    results =
      shared
      |> Task.async_stream(
        fn {master_case, branch_case} ->
          compare(hasura, uid, actor, hasura_types, ash_types, master_case, branch_case)
        end,
        timeout: :infinity,
        max_concurrency: 4,
        ordered: true
      )
      |> Enum.map(fn {:ok, result} -> result end)

    vacuous = Enum.count(results, &(elem(&1, 0) == :vacuous))
    differences = one_sided ++ Enum.flat_map(results, &elem(&1, 1))

    IO.puts(
      "#{length(shared)} cases run on both twins as #{uid} " <>
        "(#{vacuous} vacuous: fewer than 3 rows, so fewer than 3 pages), " <>
        "#{length(one_sided)} offered by one client only"
    )

    entries = __DIR__ |> Path.join("expected_differences.exs") |> Gate.load_entries!()

    differences
    |> Gate.verdict(entries, rules: ["query"], full_run?: requested == [])
    |> Gate.report!(Keyword.fetch!(opts, :out))
  end

  defp one_side(entry, kind),
    do: %Difference{
      rule: "query",
      subject: entry["description"],
      kind: kind,
      key: entry["type"] || "",
      detail: ""
    }

  defp difference(entry, kind, key, detail),
    do: [
      %Difference{
        rule: "query",
        subject: entry["description"],
        kind: kind,
        key: key,
        detail: detail
      }
    ]

  defp read_cases(path) do
    path
    |> File.stream!()
    |> Stream.map(&Jason.decode!/1)
    |> Stream.reject(&(Map.has_key?(&1, "unbuildable") or Map.has_key?(&1, "untranslatable")))
    |> Map.new(&{&1["description"], &1})
  end

  defp default_uid do
    %{rows: [[uid]]} =
      ChurchAdmin.Repo.query!("""
      select u.uid::text from auth.users_data u
      where exists (select from auth.users_permissions p where p.uid = u.uid and p.permission = 'approved')
        and exists (select from auth.users_permissions p where p.uid = u.uid and p.permission = 'readAllData')
      order by u.uid limit 1
      """)

    uid
  end

  defp compare(hasura, uid, actor, hasura_types, ash_types, master_case, branch_case) do
    type = master_case["type"]

    case Map.fetch(@roots, type) do
      :error ->
        {:ran, difference(master_case, "type_not_mapped", type, "add it to @roots")}

      {:ok, {hasura_root, ash_root}} ->
        {hasura_key, _ash_key} = Map.get(@keys, type, {"id", "id"})

        with {:ok, all} <-
               hasura_page(
                 hasura,
                 uid,
                 hasura_types,
                 hasura_root,
                 hasura_key,
                 master_case,
                 nil,
                 0
               ),
             page_size = max(div(length(all), 3), 1),
             {:ok, hasura_pages} <-
               hasura_pages(
                 hasura,
                 uid,
                 hasura_types,
                 hasura_root,
                 hasura_key,
                 master_case,
                 page_size
               ),
             {:ok, ash_pages} <- ash_pages(actor, ash_types, ash_root, branch_case, page_size) do
          verdict = if length(all) < 3, do: :vacuous, else: :ran
          {verdict, page_differences(master_case, hasura_pages, ash_pages)}
        else
          {:error, side, message} ->
            {:ran,
             difference(master_case, "failed_on_#{side}", type, String.slice(message, 0, 500))}
        end
    end
  end

  defp page_differences(entry, hasura_pages, ash_pages) do
    hasura_ids = List.flatten(hasura_pages)
    ash_ids = List.flatten(ash_pages)

    cond do
      hasura_ids == ash_ids and length(hasura_pages) == length(ash_pages) ->
        []

      Enum.sort(hasura_ids) == Enum.sort(ash_ids) ->
        index = first_difference(hasura_pages, ash_pages)

        difference(
          entry,
          "order_differs",
          entry["type"],
          "same #{length(hasura_ids)} rows, page #{index} differs: " <>
            "hasura=#{inspect(Enum.at(hasura_pages, index))} ash=#{inspect(Enum.at(ash_pages, index))}"
        )

      true ->
        missing = hasura_ids -- ash_ids
        extra = ash_ids -- hasura_ids

        difference(
          entry,
          "rows_differ",
          entry["type"],
          "hasura=#{length(hasura_ids)} ash=#{length(ash_ids)} missing_in_ash=#{inspect(Enum.take(missing, 5))} " <>
            "extra_in_ash=#{inspect(Enum.take(extra, 5))}"
        )
    end
  end

  defp first_difference(a, b) do
    Enum.find(0..max(length(a), length(b)), &(Enum.at(a, &1) != Enum.at(b, &1)))
  end

  # Master sends `where: {_and: $where}` and its orderBy plus the key
  # ascending unless the order already ends with the key.
  defp hasura_pages(hasura, uid, types, root, key, entry, page_size) do
    Stream.iterate(0, &(&1 + page_size))
    |> Enum.reduce_while({:ok, []}, fn offset, {:ok, pages} ->
      case hasura_page(hasura, uid, types, root, key, entry, page_size, offset) do
        {:ok, []} -> {:halt, {:ok, Enum.reverse(pages)}}
        {:ok, ids} when length(ids) < page_size -> {:halt, {:ok, Enum.reverse([ids | pages])}}
        {:ok, ids} -> {:cont, {:ok, [ids | pages]}}
        error -> {:halt, error}
      end
    end)
  end

  defp hasura_page(hasura, uid, types, root, key, entry, limit, offset) do
    %{"where" => where, "orderBy" => order_by} = entry["translation"]
    order_by = with_key_order(order_by, key, entry)
    {where_type, order_type} = Map.fetch!(types, root)
    limit_argument = if limit, do: ", limit: #{limit}", else: ""

    document = """
    query($where: [#{where_type}!], $orderBy: [#{order_type}!]) {
      rows: #{root}(where: {_and: $where}, orderBy: $orderBy#{limit_argument}, offset: #{offset}) { #{key} }
    }
    """

    case post(hasura, uid, document, %{"where" => where, "orderBy" => order_by}) do
      %{"data" => %{"rows" => rows}} -> {:ok, Enum.map(rows, &to_string(&1[key]))}
      body -> {:error, :hasura, inspect(body["errors"] || body)}
    end
  end

  defp with_key_order(order_by, key, entry) do
    order_by = if entry["filtered"] and order_by == [], do: [], else: order_by

    case List.last(order_by) do
      %{^key => _direction} -> order_by
      _other -> order_by ++ [%{key => "ASC"}]
    end
  end

  defp ash_pages(actor, types, root, entry, page_size) do
    %{"filter" => filter, "sort" => sort} = entry["translation"]
    sort = if sort == [], do: nil, else: sort
    {filter_type, sort_type} = Map.fetch!(types, root)

    document = """
    query($filter: #{filter_type}, $sort: [#{sort_type}], $first: Int, $after: String) {
      rows: #{root}(filter: $filter, sort: $sort, first: $first, after: $after) {
        endKeyset results { id }
      }
    }
    """

    Stream.cycle([:page])
    |> Enum.reduce_while({:ok, [], nil}, fn :page, {:ok, pages, after_keyset} ->
      variables = %{
        "filter" => filter,
        "sort" => sort,
        "first" => page_size,
        "after" => after_keyset
      }

      case absinthe(document, variables, actor) do
        {:ok, %{data: %{"rows" => %{"results" => []}}}} ->
          {:halt, {:ok, Enum.reverse(pages), nil}}

        {:ok, %{data: %{"rows" => %{"results" => results, "endKeyset" => end_keyset}}}} ->
          ids = Enum.map(results, &to_string(&1["id"]))
          pages = [ids | pages]

          if length(ids) < page_size,
            do: {:halt, {:ok, Enum.reverse(pages), nil}},
            else: {:cont, {:ok, pages, end_keyset}}

        {:ok, %{errors: errors}} ->
          {:halt, {:error, :ash, inspect(errors)}}

        other ->
          {:halt, {:error, :ash, inspect(other)}}
      end
    end)
    |> case do
      {:ok, pages, _} -> {:ok, pages}
      error -> error
    end
  end

  defp absinthe(document, variables, actor) do
    Absinthe.run(document, ChurchAdminWeb.GraphqlSchema,
      variables: variables,
      context: %{actor: actor}
    )
  end

  defp hasura_argument_types(hasura, uid) do
    %{"data" => %{"__schema" => %{"queryType" => %{"fields" => fields}}}} =
      post(
        hasura,
        uid,
        "{ __schema { queryType { fields { name args { name type { ...t } } } } } }
        fragment t on __Type { kind name ofType { kind name ofType { kind name ofType { kind name } } } }"
      )

    Map.new(fields, fn field ->
      args = Map.new(field["args"], &{&1["name"], named(&1["type"])})
      {field["name"], {args["where"], args["orderBy"]}}
    end)
  end

  defp ash_argument_types do
    {:ok, %{data: %{"__schema" => %{"queryType" => %{"fields" => fields}}}}} =
      Absinthe.run(
        "{ __schema { queryType { fields { name args { name type { ...t } } } } } }
         fragment t on __Type { kind name ofType { kind name ofType { kind name ofType { kind name } } } }",
        ChurchAdminWeb.GraphqlSchema
      )

    Map.new(fields, fn field ->
      args = Map.new(field["args"], &{&1["name"], named(&1["type"])})
      {field["name"], {args["filter"], args["sort"]}}
    end)
  end

  defp named(nil), do: nil
  defp named(%{"ofType" => nil, "name" => name}), do: name
  defp named(%{"ofType" => inner}), do: named(inner)

  defp post(hasura, uid, document, variables \\ %{}) do
    Req.post!(hasura.url,
      json: %{query: document, variables: variables},
      headers: [
        {"x-hasura-admin-secret", hasura.secret},
        {"x-hasura-role", "user"},
        {"x-hasura-user-id", uid}
      ],
      receive_timeout: 120_000
    ).body
  end
end

Logger.configure(level: :warning)
{:ok, _apps} = Application.ensure_all_started([:postgrex, :ecto_sql, :req, :absinthe])
{:ok, _repo} = ChurchAdmin.Repo.start_link()

try do
  System.argv() |> ChurchAdmin.Parity.QueryParity.run() |> System.halt()
rescue
  error ->
    IO.puts(:stderr, Exception.format(:error, error, __STACKTRACE__))
    System.halt(ChurchAdmin.Dev.Parity.Gate.harness_failure_exit_code())
end
