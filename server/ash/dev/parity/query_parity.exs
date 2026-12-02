# Rule 3, query parity: every advanced-query case dev/parity/export_query_cases.sh
# wrote (each client's own translation of the same query) runs on both twins
# as one actor: master's Hasura with role `user` on twin A, the branch's
# AshGraphql list query (run in-process with the actor) on twin B. Pages are
# a third of the result or smaller, so a result of three or more rows spans
# at least three pages; Hasura pages by offset under master's order plus the
# key (master's client appends it), Ash by keyset. The ordered ids of every
# page must match. Cases only one client offers, and cases a client offers
# but fails to translate, are differences too. Run
# through dev/parity/check.sh query; the configured database is twin B:
#
#   mix run --no-start dev/parity/query_parity.exs --hasura-url URL \
#     --admin-secret S --cases-dir DIR --out OUT.csv [--uid UID] [--case TEXT]...
#
# --uid defaults to the first approved user holding readAllData. Only a run
# without --case fails on stale expected differences. Exits 0, 1 or 2.

defmodule ChurchAdmin.Parity.QueryParity do
  alias ChurchAdmin.Authz.ActorLoader
  alias ChurchAdmin.Dev.Parity.{Difference, Gate, HasuraFilterShape, QueryCase}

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

  # Just above the seed run's share (716 of 1924) while sample values come
  # from the Patrol matrix; lower it as cases draw values from the snapshot.
  @max_vacuous_share 0.4

  def run(argv) do
    {opts, _rest} =
      OptionParser.parse!(argv,
        strict: [
          hasura_url: :string,
          admin_secret: :string,
          cases_dir: :string,
          out: :string,
          uid: :string,
          case: :keep,
          timings: :string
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

    {master, master_untranslatable} = read_cases(Path.join(cases_dir, "query-cases-master.jsonl"))
    {branch, branch_untranslatable} = read_cases(Path.join(cases_dir, "query-cases-branch.jsonl"))

    selected? = fn description ->
      requested == [] or Enum.any?(requested, &String.contains?(description, &1))
    end

    branch_offered = Map.merge(branch, branch_untranslatable)
    branch_description = &branch_description(&1, branch_offered)

    paired =
      master |> Map.merge(master_untranslatable) |> Map.keys() |> MapSet.new(branch_description)

    one_sided =
      for(
        {description, entry} <- master,
        selected?.(description),
        not Map.has_key?(branch_offered, branch_description.(description)),
        do: one_side(entry, "case_only_in_master")
      ) ++
        for {description, entry} <- branch,
            selected?.(description),
            not MapSet.member?(paired, description),
            do: one_side(entry, "case_only_in_branch")

    untranslatable =
      untranslatable_differences(
        master_untranslatable,
        branch_untranslatable,
        branch_description,
        selected?
      )

    hasura_types = hasura_argument_types(hasura, uid)
    ash_types = ash_argument_types()

    sides = %{
      hasura: hasura,
      uid: uid,
      actor: actor,
      hasura_types: hasura_types,
      ash_types: ash_types,
      filter_schema: hasura_filter_schema(hasura, uid),
      master: master,
      branch_case: &Map.get(branch, branch_description.(&1))
    }

    shared =
      for {description, master_case} <- master,
          selected?.(description),
          branch_case = Map.get(branch, branch_description.(description)),
          branch_case != nil,
          do: {master_case, branch_case}

    if timings_out = opts[:timings] do
      write_timings(sides, shared, timings_out)
    else
      compare_all(sides, shared, %{one_sided: one_sided, untranslatable: untranslatable}, opts)
    end
  end

  defp untranslatable_differences(master, branch, branch_description, selected?) do
    paired_with_master = master |> Map.keys() |> MapSet.new(branch_description)

    for(
      {description, entry} <- master,
      selected?.(description),
      do:
        case Map.fetch(branch, branch_description.(description)) do
          {:ok, branch_entry} ->
            one_side(
              entry,
              "case_untranslatable_in_both",
              "master: #{entry["untranslatable"]}; branch: #{branch_entry["untranslatable"]}"
            )

          :error ->
            one_side(entry, "case_untranslatable_in_master", entry["untranslatable"])
        end
    ) ++
      for {description, entry} <- branch,
          selected?.(description),
          not MapSet.member?(paired_with_master, description),
          do: one_side(entry, "case_untranslatable_in_branch", entry["untranslatable"])
  end

  defp compare_all(sides, shared, unrun, opts) do
    %{one_sided: one_sided, untranslatable: untranslatable} = unrun
    requested = Keyword.get_values(opts, :case)

    %{hasura: hasura, uid: uid, actor: actor, hasura_types: hasura_types, ash_types: ash_types} =
      sides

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
    proven = Enum.count(results, &(elem(&1, 0) == :ran))

    compared = results |> Enum.flat_map(&elem(&1, 1)) |> Enum.map(&with_shape_facts(&1, sides))

    differences =
      one_sided ++
        untranslatable ++ compared ++ vacuous_share_difference(vacuous, length(shared))

    IO.puts(
      "#{length(shared)} cases run on both twins as #{uid}: #{proven} spanning at least " <>
        "three pages, #{vacuous} vacuous (fewer than three rows; not counted as passes, " <>
        "at most #{round(@max_vacuous_share * 100)}% allowed); " <>
        "#{length(one_sided)} offered by one client only, " <>
        "#{length(untranslatable)} offered but not translated by a client"
    )

    entries = __DIR__ |> Path.join("expected_differences.exs") |> Gate.load_entries!()

    differences
    |> Gate.verdict(entries,
      rules: ["query"],
      full_run?: requested == [],
      components: &QueryCase.components(&1.subject)
    )
    |> Gate.report!(Keyword.fetch!(opts, :out))
  end

  # The key of a compared plain case's difference is its type followed by the
  # facts about master's filter that decide known difference classes, so
  # expected entries can match the cause instead of listing case names. A
  # combination gets none: it is explained by its components (Gate) or not.
  defp with_shape_facts(%Difference{kind: kind} = difference, sides)
       when kind in ["rows_differ", "order_differs"] do
    if QueryCase.components(difference.subject) == [],
      do: plain_case_with_shape_facts(difference, sides),
      else: difference
  end

  defp with_shape_facts(difference, _sides), do: difference

  defp plain_case_with_shape_facts(difference, sides) do
    master_case = Map.fetch!(sides.master, difference.subject)

    facts =
      HasuraFilterShape.facts(
        master_case["translation"]["where"],
        sides.hasura_types |> Map.fetch!(hasura_root(master_case)) |> elem(0),
        sides.filter_schema
      ) ++ is_empty_facts(master_case, sides)

    %{difference | key: Enum.join([difference.key | facts], "; ")}
  end

  defp hasura_root(master_case), do: @roots |> Map.fetch!(master_case["type"]) |> elem(0)

  # Class A: master's multi-select "is empty" sends its "is not empty" filter.
  # The branch's "is empty" is then only explained when it and the branch's
  # "is not empty" partition the list.
  defp is_empty_facts(master_case, sides) do
    with {:ok, twin} <- QueryCase.not_empty_twin(master_case["description"]),
         %{"translation" => same} <- Map.get(sides.master, twin),
         true <- same == master_case["translation"],
         branch_empty when branch_empty != nil <- sides.branch_case.(master_case["description"]),
         branch_non_empty when branch_non_empty != nil <- sides.branch_case.(twin) do
      ash_root = @roots |> Map.fetch!(master_case["type"]) |> elem(1)
      every_row = %{"translation" => %{"filter" => nil, "sort" => []}}

      [empty, non_empty, all] =
        Enum.map([branch_empty, branch_non_empty, every_row], fn branch_case ->
          {:ok, pages} =
            ash_pages(
              sides.actor,
              sides.ash_types,
              ash_root,
              branch_case,
              max_page_size(master_case["type"])
            )

          List.flatten(pages)
        end)

      if QueryCase.partition?(empty, non_empty, all),
        do: ["master sends isNotEmpty for isEmpty, branch partitions"],
        else: ["master sends isNotEmpty for isEmpty, branch does not partition"]
    else
      _not_class_a -> []
    end
  end

  defp hasura_filter_schema(hasura, uid) do
    %{"data" => %{"__schema" => %{"types" => types}}} =
      post(
        hasura,
        uid,
        "{ __schema { types { name fields { name type { ...t } } inputFields { name type { ...t } } } } }
        fragment t on __Type { kind name ofType { kind name ofType { kind name ofType { kind name } } } }"
      )

    HasuraFilterShape.schema_from_introspection(types)
  end

  defp write_timings(sides, shared, out) do
    root_lists =
      for {type, _roots} <- @roots do
        {%{
           "description" => "#{type} list",
           "type" => type,
           "filtered" => false,
           "translation" => %{"where" => [], "orderBy" => []}
         }, %{"translation" => %{"filter" => nil, "sort" => []}}}
      end

    rows =
      for {kind, cases} <- [{"root", root_lists}, {"search", shared}],
          {master_case, branch_case} <- cases,
          {:ok, {hasura_root, ash_root}} = Map.fetch(@roots, master_case["type"]),
          timing = time_case(sides, hasura_root, ash_root, master_case, branch_case),
          timing != nil do
        [kind, master_case["description"] | timing]
      end

    lines =
      for row <- [["kind", "subject", "rows", "hasura_ms", "ash_ms"] | rows],
          do: Enum.map_join(row, ",", &csv_field/1)

    File.write!(out, Enum.join(lines, "\n") <> "\n")

    print_table("root lists", Enum.filter(rows, &(hd(&1) == "root")))

    print_table(
      "20 slowest searches",
      rows
      |> Enum.filter(&(hd(&1) == "search"))
      |> Enum.sort_by(fn [_, _, _, hasura_ms, ash_ms] -> -max(hasura_ms, ash_ms) end)
      |> Enum.take(20)
    )

    IO.puts("timings of #{length(rows)} queries in #{out}")
    0
  end

  defp time_case(sides, hasura_root, ash_root, master_case, branch_case) do
    key = master_case["type"] |> then(&Map.get(@keys, &1, {"id", "id"})) |> elem(0)

    hasura_run = fn ->
      hasura_page(
        sides.hasura,
        sides.uid,
        sides.hasura_types,
        hasura_root,
        key,
        master_case,
        100,
        0
      )
    end

    ash_run = fn -> ash_first_page(sides.actor, sides.ash_types, ash_root, branch_case, 100) end

    with {{:ok, ids}, hasura_ms} <- median_ms(hasura_run),
         {{:ok, _ash_ids}, ash_ms} <- median_ms(ash_run) do
      [length(ids), hasura_ms, ash_ms]
    else
      _failed -> nil
    end
  end

  defp median_ms(run) do
    timed =
      for _attempt <- 1..3 do
        {microseconds, result} = :timer.tc(run)
        {result, microseconds / 1000}
      end

    {elem(hd(timed), 0),
     timed |> Enum.map(&elem(&1, 1)) |> Enum.sort() |> Enum.at(1) |> Float.round(1)}
  end

  defp print_table(title, rows) do
    IO.puts("\n#{title}\n" <> String.pad_trailing("query", 70) <> "   rows  hasura ms     ash ms")

    for [_kind, subject, count, hasura_ms, ash_ms] <- rows do
      IO.puts(
        String.pad_trailing(String.slice(subject, 0, 70), 70) <>
          String.pad_leading(to_string(count), 7) <>
          String.pad_leading(to_string(hasura_ms), 11) <>
          String.pad_leading(to_string(ash_ms), 11)
      )
    end
  end

  defp csv_field(value) do
    value = to_string(value)

    if String.contains?(value, [",", "\"", "\n"]),
      do: ~s("#{String.replace(value, "\"", "\"\"")}"),
      else: value
  end

  defp vacuous_share_difference(_vacuous, 0), do: []

  defp vacuous_share_difference(vacuous, total) when vacuous / total <= @max_vacuous_share,
    do: []

  defp vacuous_share_difference(vacuous, total),
    do: [
      %Difference{
        rule: "query",
        subject: "all cases",
        kind: "too_many_vacuous_cases",
        detail: "#{vacuous} of #{total} cases have fewer than three rows"
      }
    ]

  # Master's client walks a many-to-many through its join rows
  # (`adminUsers.user`); the branch's offers the related rows themselves
  # (decisions 50 and 62). A null check on the join row's target is master's
  # spelling of an empty check on the list.
  @flattened_join_rows ~w(adminUsers.user areas.area children.child hobbies.hobby parents.parent streets.street tags.tag)

  defp branch_description(description, branch) do
    with false <- Map.has_key?(branch, description),
         [type, path, operator] <- String.split(description, " ", parts: 3),
         true <- path in @flattened_join_rows,
         [relationship, _target] = String.split(path, "."),
         paired = "#{type} #{relationship} #{list_operator(operator)}",
         true <- Map.has_key?(branch, paired) do
      paired
    else
      _unpaired -> description
    end
  end

  defp list_operator("PrimitiveOperator.isNull"), do: "MultiSelectOperator.isEmpty"
  defp list_operator("PrimitiveOperator.isNotNull"), do: "MultiSelectOperator.isNotEmpty"
  defp list_operator(operator), do: operator

  defp one_side(entry, kind, detail \\ ""),
    do: %Difference{
      rule: "query",
      subject: entry["description"],
      kind: kind,
      key: entry["type"] || "",
      detail: detail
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
    cases =
      path
      |> File.stream!()
      |> Enum.map(&Jason.decode!/1)
      |> Enum.reject(&Map.has_key?(&1, "unbuildable"))

    duplicates =
      cases |> Enum.frequencies_by(& &1["description"]) |> Enum.filter(&(elem(&1, 1) > 1))

    if duplicates != [],
      do:
        raise("#{path} repeats case descriptions: #{inspect(Enum.map(duplicates, &elem(&1, 0)))}")

    {untranslatable, translated} = Enum.split_with(cases, &Map.has_key?(&1, "untranslatable"))

    {Map.new(translated, &{&1["description"], &1}),
     Map.new(untranslatable, &{&1["description"], &1})}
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
             page_size = min(max(div(length(all), 3), 1), max_page_size(type)),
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
          {:error, :hasura, message} ->
            ash_outcome = ash_pages(actor, ash_types, ash_root, branch_case, max_page_size(type))

            {:ran,
             difference(master_case, "failed_on_hasura", type, String.slice(message, 0, 500)) ++
               ash_failure(master_case, type, ash_outcome)}

          {:error, :ash, message} ->
            {:ran, difference(master_case, "failed_on_ash", type, String.slice(message, 0, 500))}
        end
    end
  end

  defp ash_failure(_entry, _type, {:ok, _pages}), do: []

  defp ash_failure(entry, type, {:error, :ash, message}),
    do: difference(entry, "failed_on_ash", type, String.slice(message, 0, 500))

  defp max_page_size(type) do
    graphql_type = type |> Macro.underscore() |> String.to_existing_atom()

    :church_admin
    |> Application.fetch_env!(:ash_domains)
    |> Enum.flat_map(&Ash.Domain.Info.resources/1)
    |> Enum.find(&(AshGraphql.Resource.Info.type(&1) == graphql_type))
    |> case do
      nil -> 1000
      resource -> resource |> Ash.Resource.Info.primary_action!(:read) |> page_limit()
    end
  end

  defp page_limit(%{pagination: %{max_page_size: size}}) when is_integer(size), do: size
  defp page_limit(_action), do: 1000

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

  defp hasura_pages(hasura, uid, types, root, key, entry, page_size) do
    0
    |> Stream.iterate(&(&1 + page_size))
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
    %{"where" => where, "orderBy" => master_order_by} = entry["translation"]
    order_by = with_key_order(master_order_by, key)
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

  defp with_key_order(order_by, key) do
    case List.last(order_by) do
      %{^key => _direction} -> order_by
      _other -> order_by ++ [%{key => "ASC"}]
    end
  end

  defp ash_pages(actor, types, root, entry, page_size) do
    %{"filter" => filter, "sort" => sort_input} = entry["translation"]
    sort = if sort_input == [], do: nil, else: sort_input
    {filter_type, sort_type} = Map.fetch!(types, root)

    document = """
    query($filter: #{filter_type}, $sort: [#{sort_type}], $first: Int, $after: String) {
      rows: #{root}(filter: $filter, sort: $sort, first: $first, after: $after) {
        endKeyset results { id }
      }
    }
    """

    [:page]
    |> Stream.cycle()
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

  defp ash_first_page(actor, types, root, entry, size) do
    %{"filter" => filter, "sort" => sort_input} = entry["translation"]
    sort = if sort_input == [], do: nil, else: sort_input
    {filter_type, sort_type} = Map.fetch!(types, root)

    document = """
    query($filter: #{filter_type}, $sort: [#{sort_type}], $first: Int) {
      rows: #{root}(filter: $filter, sort: $sort, first: $first) { results { id } }
    }
    """

    case absinthe(document, %{"filter" => filter, "sort" => sort, "first" => size}, actor) do
      {:ok, %{data: %{"rows" => %{"results" => results}}}} -> {:ok, Enum.map(results, & &1["id"])}
      other -> {:error, :ash, inspect(other)}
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

try do
  Logger.configure(level: :warning)
  {:ok, _apps} = Application.ensure_all_started([:postgrex, :ecto_sql, :req, :absinthe])
  {:ok, _repo} = ChurchAdmin.Repo.start_link()

  System.argv() |> ChurchAdmin.Parity.QueryParity.run() |> System.halt()
rescue
  error ->
    IO.puts(:stderr, Exception.format(:error, error, __STACKTRACE__))
    System.halt(ChurchAdmin.Dev.Parity.Gate.harness_failure_exit_code())
catch
  kind, reason ->
    IO.puts(:stderr, Exception.format(kind, reason, __STACKTRACE__))
    System.halt(ChurchAdmin.Dev.Parity.Gate.harness_failure_exit_code())
end
