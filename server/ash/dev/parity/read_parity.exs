# Rule 2, read parity: per user and root, what master's Hasura on twin A
# returns with role `user` against what Ash reads on twin B with that user's
# actor: the same keys, edit flags, every field both sides expose (a field
# only one side exposes is a difference too) and the same count. Run against
# the twins (dev/parity/twins.sh up); the configured database is twin B:
#
#   mix run --no-start dev/parity/read_parity.exs --hasura-url URL \
#     --admin-secret S --out OUT.csv [--uid UID]... [--root NAME]...
#
# Without --uid it checks every auth.users_data uid plus an anonymous request,
# without --root every root of dev/equivalence_roots.exs; only a run with
# neither fails on stale expected differences. Exits 0, 1 or 2 (see
# ChurchAdmin.Dev.Parity.Gate). A unit that adds read policies for a resource
# adds its root to dev/equivalence_roots.exs.

defmodule ChurchAdmin.Parity.ReadParity do
  alias ChurchAdmin.Authz.{Actor, ActorLoader}
  alias ChurchAdmin.Dev.Parity.{Difference, Gate, Values}
  alias ChurchAdmin.Equivalence.Roots
  alias ChurchAdmin.People.Person

  def run(argv) do
    {opts, _rest} =
      OptionParser.parse!(argv,
        strict: [
          hasura_url: :string,
          admin_secret: :string,
          out: :string,
          uid: :keep,
          root: :keep
        ]
      )

    hasura = %{
      url: Keyword.fetch!(opts, :hasura_url),
      secret: Keyword.fetch!(opts, :admin_secret)
    }

    requested_uids = Keyword.get_values(opts, :uid)
    requested_roots = Keyword.get_values(opts, :root)
    uids = if requested_uids == [], do: [nil | all_uids()], else: requested_uids

    roots =
      Enum.filter(Roots.roots(), &(requested_roots == [] or &1.name in requested_roots))

    schema = hasura_schema(hasura)
    remember_user_classes()
    {admin_roots, user_roots} = Enum.split_with(roots, &Map.get(&1, :admin, false))

    field_maps = Map.new(roots, &{&1.name, field_map(&1, schema)})

    field_differences =
      Enum.flat_map(roots, fn root -> field_map_differences(root, field_maps[root.name]) end)

    results =
      for(uid <- uids, root <- user_roots, do: {uid, root}) ++
        for(root <- admin_roots, do: {:admin, root})

    compared =
      results
      |> Task.async_stream(
        fn {uid, root} -> compare(hasura, schema, uid, root, field_maps[root.name]) end,
        timeout: :infinity,
        max_concurrency: 4
      )
      |> Enum.map(fn {:ok, result} -> result end)

    differences = field_differences ++ Enum.flat_map(compared, &elem(&1, 1))
    rows = compared |> Enum.map(&elem(elem(&1, 0), 0)) |> Enum.sum()
    field_values = compared |> Enum.map(&elem(elem(&1, 0), 1)) |> Enum.sum()

    IO.puts(
      "#{length(uids)} users x #{length(user_roots)} roots and #{length(admin_roots)} admin roots, " <>
        "#{rows} rows visible through Hasura, #{field_values} field values compared"
    )

    entries = __DIR__ |> Path.join("expected_differences.exs") |> Gate.load_entries!()
    full_run? = requested_uids == [] and requested_roots == []

    differences
    |> Gate.verdict(entries, rules: ["read"], full_run?: full_run?)
    |> Gate.report!(Keyword.fetch!(opts, :out))
  end

  defp compare(hasura, schema, uid, root, field_map) do
    user = user_label(uid)
    hasura_rows = hasura_rows(hasura, uid, root, field_map)
    {ash_rows, own_person_keys} = ash_rows(uid, root, field_map)

    missing =
      for key <- Map.keys(hasura_rows) -- Map.keys(ash_rows),
          do: difference(root, user, "missing_in_ash", key)

    extra =
      for key <- Map.keys(ash_rows) -- Map.keys(hasura_rows),
          do: difference(root, user, extra_kind(key, own_person_keys), key)

    both =
      for {key, hasura_row} <- hasura_rows,
          ash_row = Map.get(ash_rows, key),
          do: {key, hasura_row, ash_row}

    flags =
      for {key, {hasura_flag, _}, {ash_flag, _}} <- both,
          ash_flag != hasura_flag,
          do: difference(root, user, "flag_differs", key, "hasura=#{hasura_flag} ash=#{ash_flag}")

    values =
      for {key, {_, hasura_values}, {_, ash_values}} <- both,
          {field, hasura_value} <- hasura_values,
          ash_value <- [Map.fetch!(ash_values, field)],
          ash_value != hasura_value,
          do:
            difference(
              root,
              user,
              "value_differs",
              "#{key}.#{field}",
              "hasura=#{inspect(hasura_value)} ash=#{inspect(ash_value)}"
            )

    counts = count_differences(hasura, schema, uid, root)

    field_values =
      both |> Enum.map(fn {_key, {_, fields}, _ash} -> map_size(fields) end) |> Enum.sum()

    {{map_size(hasura_rows), field_values}, missing ++ extra ++ flags ++ values ++ counts}
  end

  # Decision 110 lets an unapproved user read their own person and the rows
  # hung off it, so an entry can explain those without explaining another
  # person's rows.
  defp extra_kind(key, own_person_keys) do
    if MapSet.member?(own_person_keys, key),
      do: "extra_in_ash_own_person",
      else: "extra_in_ash"
  end

  defp difference(root, user, kind, key, detail \\ ""),
    do: %Difference{
      rule: "read",
      subject: root.name,
      kind: kind,
      key: key,
      user: user,
      detail: detail
    }

  defp user_label(:admin), do: "admin"
  defp user_label(nil), do: "anonymous"
  defp user_label(uid), do: "#{:persistent_term.get({__MODULE__, :user_classes})[uid]}:#{uid}"

  defp remember_user_classes do
    %{rows: rows} =
      ChurchAdmin.Repo.query!("""
      select u.uid::text,
             case when exists (select from auth.users_permissions p
                               where p.uid = u.uid and p.permission = 'approved')
                  then 'approved' else 'unapproved' end || '/' || u.user_type
      from auth.users_data u
      """)

    :persistent_term.put({__MODULE__, :user_classes}, Map.new(rows, &List.to_tuple/1))
  end

  defp field_map(%{hasura: root_field} = root, schema)
       when not is_map_key(root, :via) and not is_map_key(root, :nested) and
              not is_map_key(root, :through) do
    hasura_field_kinds =
      schema
      |> Map.fetch!(:root_types)
      |> Map.fetch!(root_field)
      |> then(&Map.fetch!(schema.scalar_fields, &1))

    hasura_fields = Enum.map(hasura_field_kinds, &elem(&1, 0))
    enum_fields = for {field, "ENUM"} <- hasura_field_kinds, do: field

    explicit = Map.get(root, :values, [])
    flag = root |> Map.get(:flag) |> List.wrap()
    keys = root.key
    claimed = Enum.map(explicit ++ flag ++ keys, &elem(&1, 0))
    claimed_ash = Enum.map(explicit ++ flag ++ keys, &elem(&1, 1))

    ash_fields = ash_public_fields(root.resource)

    {mapped, missing} =
      hasura_fields
      |> Enum.reject(&(&1 in claimed))
      |> Enum.reduce({explicit, []}, fn field, {mapped, missing} ->
        case Map.fetch(ash_fields, Macro.underscore(field)) do
          {:ok, ash_name} -> {[{field, ash_name} | mapped], missing}
          :error -> {mapped, [field | missing]}
        end
      end)

    mapped_ash = Enum.map(mapped, &elem(&1, 1))

    extra =
      ash_fields
      |> Map.values()
      |> Enum.uniq()
      |> Enum.reject(&(&1 in mapped_ash or &1 in claimed_ash))

    ash_enum_fields =
      for {field, ash_name} <- mapped, ash_enum?(root.resource, ash_name), do: field

    %{
      values: Enum.reverse(mapped),
      enum_fields: enum_fields ++ ash_enum_fields,
      missing_in_ash: Enum.sort(missing),
      extra_in_ash: Enum.sort(extra)
    }
  end

  defp field_map(root, _schema),
    do: %{
      values: Map.get(root, :values, []),
      enum_fields: [],
      missing_in_ash: [],
      extra_in_ash: []
    }

  defp ash_enum?(resource, name) do
    case Ash.Resource.Info.attribute(resource, name) do
      %{type: type} -> Spark.implements_behaviour?(type, Ash.Type.Enum)
      nil -> false
    end
  end

  defp ash_public_fields(resource) do
    attributes =
      for attribute <- Ash.Resource.Info.public_attributes(resource),
          name <- Enum.uniq([to_string(attribute.name), to_string(attribute.source)]),
          do: {name, attribute.name}

    calculations =
      for calculation <- Ash.Resource.Info.public_calculations(resource),
          calculation.arguments == [],
          do: {to_string(calculation.name), calculation.name}

    aggregates =
      for aggregate <- Ash.Resource.Info.public_aggregates(resource),
          do: {to_string(aggregate.name), aggregate.name}

    Map.new(attributes ++ calculations ++ aggregates)
  end

  defp field_map_differences(root, field_map) do
    Enum.map(field_map.missing_in_ash, &difference(root, "", "field_missing_in_ash", &1)) ++
      Enum.map(field_map.extra_in_ash, &difference(root, "", "field_extra_in_ash", to_string(&1)))
  end

  defp count_differences(_hasura, _schema, nil, _root), do: []

  defp count_differences(hasura, schema, uid, %{hasura: root_field} = root)
       when not is_map_key(root, :via) and not is_map_key(root, :nested) and
              not is_map_key(root, :through) do
    aggregate_field = root_field <> "Aggregate"

    if MapSet.member?(schema.aggregate_roots, aggregate_field) do
      document = "{ rows: #{aggregate_field} { aggregate { count } } }"
      hasura_count = hasura_query!(hasura, uid, document)["aggregate"]["count"]
      ash_count = Ash.count!(root.resource, actor: actor_for(uid))

      if hasura_count == ash_count,
        do: [],
        else: [
          difference(
            root,
            user_label(uid),
            "count_differs",
            "",
            "hasura=#{hasura_count} ash=#{ash_count}"
          )
        ]
    else
      []
    end
  end

  defp count_differences(_hasura, _schema, _uid, _root), do: []

  defp hasura_rows(_hasura, nil, _root, _field_map), do: %{}

  defp hasura_rows(hasura, uid, %{via: via} = root, _field_map) do
    page = Map.get(root, :page, 100_000)
    nested = Enum.map_join(root.key, " ", &elem(&1, 0))

    page_offsets = Stream.iterate(0, &(&1 + page))

    Enum.reduce_while(page_offsets, %{}, fn offset, rows ->
      document =
        "{ rows: #{root.hasura}(limit: #{page}, offset: #{offset}, orderBy: [{id: ASC}]) " <>
          "{ id #{via.path} { #{nested} } } }"

      page_rows = hasura_query!(hasura, uid, document)

      rows =
        for entity <- page_rows, nested_row = entity[via.path], into: rows do
          {hasura_key(nested_row, root), {false, %{}}}
        end

      if length(page_rows) < page, do: {:halt, rows}, else: {:cont, rows}
    end)
  end

  defp hasura_rows(hasura, uid, %{nested: nested} = root, _field_map) do
    page = Map.get(root, :page, 100_000)
    parent_fields = Enum.map_join(root.key, " ", &elem(&1, 0))
    child_fields = Enum.map_join(nested.key, " ", &elem(&1, 0))
    order = Enum.map_join(root.key, ", ", fn {field, _} -> "{#{field}: ASC}" end)
    page_offsets = Stream.iterate(0, &(&1 + page))

    rows =
      Enum.reduce_while(page_offsets, %{}, fn offset, acc ->
        document =
          "{ rows: #{root.hasura}(limit: #{page}, offset: #{offset}, orderBy: [#{order}]) " <>
            "{ #{parent_fields} #{nested.field} { #{child_fields} } } }"

        page_rows = hasura_query!(hasura, uid, document)

        acc =
          for parent <- page_rows, child <- parent[nested.field], into: acc do
            {nested_key(parent, child, root), {false, %{}}}
          end

        if length(page_rows) < page, do: {:halt, acc}, else: {:cont, acc}
      end)

    rows
  end

  defp hasura_rows(hasura, uid, root, field_map) do
    page = Map.get(root, :page, 100_000)

    key_fields = Enum.map(root.key, &elem(&1, 0))
    flag_fields = root |> flag_field() |> List.wrap()
    value_fields = Enum.map(field_map.values, &elem(&1, 0))
    fields = Enum.uniq(key_fields ++ flag_fields ++ value_fields)

    {root_field, selection, order} = hasura_selection(root, fields)
    page_offsets = Stream.iterate(0, &(&1 + page))

    rows =
      Enum.reduce_while(page_offsets, %{}, fn offset, acc ->
        document =
          "{ rows: #{root_field}(limit: #{page}, offset: #{offset}, orderBy: [#{order}]) { #{selection} } }"

        page_rows = hasura_query!(hasura, uid, document)
        rows = unwrap_through(page_rows, root)

        acc =
          Enum.into(rows, acc, &{hasura_key(&1, root), hasura_row_value(&1, root, field_map)})

        if length(page_rows) < page, do: {:halt, acc}, else: {:cont, acc}
      end)

    rows
  end

  defp hasura_row_value(row, root, field_map) do
    values =
      Map.new(field_map.values, fn {field, _attribute} ->
        {field, comparable(row[field], field, field_map)}
      end)

    {row[flag_field(root)] == true, values}
  end

  # Hasura names enum values in camelCase (graphql-default) and serves Postgres
  # enums as stored (camelCase here); Ash names them in snake case.
  defp comparable(value, field, field_map) do
    if field in field_map.enum_fields and not is_nil(value),
      do: value |> to_string() |> Macro.underscore(),
      else: Values.normalize(value)
  end

  defp hasura_selection(%{through: {parent, relationship}}, fields),
    do: {parent, "#{relationship} { #{Enum.join(fields, " ")} }", "{id: ASC}"}

  defp hasura_selection(root, fields) do
    order = Enum.map_join(root.key, ", ", fn {field, _} -> "{#{field}: ASC}" end)
    {root.hasura, Enum.join(fields, " "), order}
  end

  defp unwrap_through(rows, %{through: {_parent, relationship}}),
    do: rows |> Enum.map(& &1[relationship]) |> Enum.reject(&is_nil/1)

  defp unwrap_through(rows, _root), do: rows

  defp hasura_query!(hasura, uid, document) do
    response =
      Req.post!(hasura.url,
        json: %{query: document},
        headers: hasura_headers(hasura, uid),
        receive_timeout: 600_000
      )

    case response.body do
      %{"data" => %{"rows" => rows}} -> rows
      body -> raise "Hasura failed for #{inspect(uid)}: #{inspect(body)}"
    end
  end

  defp hasura_headers(hasura, :admin), do: [{"x-hasura-admin-secret", hasura.secret}]

  defp hasura_headers(hasura, uid) do
    [
      {"x-hasura-admin-secret", hasura.secret},
      {"x-hasura-role", "user"},
      {"x-hasura-user-id", uid || "00000000-0000-0000-0000-000000000000"}
    ]
  end

  defp hasura_schema(hasura) do
    document = """
    { rows: __schema { queryType { fields { name args { name } type { ...unwrapped } } }
      types { name kind fields { name args { name } type { ...unwrapped } } } } }
    fragment unwrapped on __Type { kind name ofType { kind name ofType { kind name
      ofType { kind name } } } }
    """

    %{"queryType" => %{"fields" => root_fields}, "types" => types} =
      hasura_query!(hasura, nil, document)

    root_types =
      Map.new(root_fields, fn field -> {field["name"], named_type(field["type"]).name} end)

    scalar_fields =
      for %{"kind" => "OBJECT", "fields" => fields, "name" => name} <- types, into: %{} do
        {name, scalar_field_names(fields)}
      end

    aggregate_roots =
      for field <- root_fields,
          String.ends_with?(field["name"], "Aggregate"),
          into: MapSet.new() do
        field["name"]
      end

    %{root_types: root_types, scalar_fields: scalar_fields, aggregate_roots: aggregate_roots}
  end

  defp scalar_field_names(fields) do
    for field <- fields,
        field["args"] == [],
        kind = named_type(field["type"]).kind,
        kind in ["SCALAR", "ENUM"],
        do: {field["name"], kind}
  end

  defp named_type(%{"ofType" => nil} = type), do: %{kind: type["kind"], name: type["name"]}

  defp named_type(%{"kind" => kind, "ofType" => inner}) when kind in ["NON_NULL", "LIST"],
    do: named_type(inner)

  defp named_type(type), do: %{kind: type["kind"], name: type["name"]}

  defp actor_for(:admin), do: Actor.system()
  defp actor_for(uid) when is_binary(uid), do: ActorLoader.load(uid)
  defp actor_for(nil), do: nil

  defp ash_rows(uid, %{nested: nested} = root, _field_map) do
    attributes = Enum.map(root.key, &elem(&1, 1))
    child_attributes = Enum.map(nested.key, &elem(&1, 1))

    root.resource
    |> Ash.Query.load(nested.relationship)
    |> Ash.read!(actor: actor_for(uid), page: false)
    |> Enum.flat_map(fn parent ->
      for child <- Map.fetch!(parent, nested.relationship) do
        parent_key = Enum.map_join(attributes, "|", &key_part(Map.fetch!(parent, &1)))
        child_key = Enum.map_join(child_attributes, "|", &key_part(Map.fetch!(child, &1)))
        {parent_key <> "|" <> child_key, {false, %{}}}
      end
    end)
    |> Map.new()
    |> then(&{&1, MapSet.new()})
  end

  defp ash_rows(uid, root, field_map) do
    attributes = Enum.map(root.key, &elem(&1, 1))
    flag_attributes = root |> flag_attribute() |> List.wrap()

    loadable =
      loadable_fields(root.resource, flag_attributes ++ Enum.map(field_map.values, &elem(&1, 1)))

    records =
      root.resource
      |> Ash.Query.load(loadable)
      |> Ash.read!(actor: actor_for(uid), page: false)
      |> Enum.filter(&of_via_table?(&1, root))

    key_of = fn row -> Enum.map_join(attributes, "|", &key_part(Map.fetch!(row, &1))) end
    own_person_ids = own_person_ids(uid)

    {Map.new(records, &{key_of.(&1), ash_row_value(&1, root, field_map)}),
     for(
       row <- records,
       of_own_person?(row, root, own_person_ids),
       into: MapSet.new(),
       do: key_of.(row)
     )}
  end

  defp own_person_ids(uid) when is_binary(uid) do
    %{rows: rows} =
      ChurchAdmin.Repo.query!("select id::text from persons where uid = $1", [
        Ecto.UUID.dump!(uid)
      ])

    rows |> List.flatten() |> MapSet.new()
  end

  defp own_person_ids(_admin_or_anonymous), do: MapSet.new()

  defp of_own_person?(row, root, own_person_ids) do
    person_id =
      cond do
        root.resource == Person -> row.id
        Map.get(row, :table) == "persons" -> Map.get(row, :record_id)
        true -> Map.get(row, :person_id)
      end

    person_id != nil and MapSet.member?(own_person_ids, to_string(person_id))
  end

  defp loadable_fields(resource, names) do
    Enum.filter(names, fn name ->
      Ash.Resource.Info.calculation(resource, name) || Ash.Resource.Info.aggregate(resource, name)
    end)
  end

  defp of_via_table?(row, %{via: %{table: table}}) when is_binary(table), do: row.table == table
  defp of_via_table?(_row, _root), do: true

  defp ash_row_value(row, root, field_map) do
    values =
      Map.new(field_map.values, fn {field, attribute} ->
        {field, row |> Map.fetch!(attribute) |> ash_value() |> comparable(field, field_map)}
      end)

    {ash_flag(row, root), values}
  end

  defp ash_value(%Ash.ForbiddenField{}), do: :forbidden_field
  defp ash_value(%Ash.CiString{} = value), do: Ash.CiString.value(value)
  defp ash_value(value), do: value

  defp ash_flag(row, %{flag: {_, attribute}}), do: Map.fetch!(row, attribute) == true
  defp ash_flag(_row, _root), do: false

  defp nested_key(parent, child, %{nested: nested} = root),
    do:
      hasura_key(parent, root) <>
        "|" <> Enum.map_join(nested.key, "|", fn {field, _} -> key_part(child[field]) end)

  defp hasura_key(row, root),
    do: Enum.map_join(root.key, "|", fn {field, _} -> key_part(row[field]) end)

  # Hasura prints timestamps as "2026-03-01T09:00:00.1+00:00", Ash as DateTime.
  defp key_part(%DateTime{} = value), do: value |> DateTime.to_unix(:microsecond) |> to_string()

  defp key_part(value) when is_binary(value) do
    case DateTime.from_iso8601(value) do
      {:ok, datetime, _offset} -> key_part(datetime)
      {:error, _reason} -> value
    end
  end

  defp key_part(value), do: to_string(value)

  defp flag_field(%{flag: {field, _}}), do: field
  defp flag_field(_root), do: nil

  defp flag_attribute(%{flag: {_, attribute}}), do: attribute
  defp flag_attribute(_root), do: nil

  defp all_uids do
    %{rows: rows} = ChurchAdmin.Repo.query!("select uid::text from auth.users_data order by uid")
    List.flatten(rows)
  end
end

try do
  Code.require_file("../equivalence_roots.exs", __DIR__)
  Logger.configure(level: :warning)
  {:ok, _apps} = Application.ensure_all_started([:postgrex, :ecto_sql, :req])
  {:ok, _repo} = ChurchAdmin.Repo.start_link()

  System.argv() |> ChurchAdmin.Parity.ReadParity.run() |> System.halt()
rescue
  error ->
    IO.puts(:stderr, Exception.format(:error, error, __STACKTRACE__))
    System.halt(ChurchAdmin.Dev.Parity.Gate.harness_failure_exit_code())
catch
  kind, reason ->
    IO.puts(:stderr, Exception.format(kind, reason, __STACKTRACE__))
    System.halt(ChurchAdmin.Dev.Parity.Gate.harness_failure_exit_code())
end
