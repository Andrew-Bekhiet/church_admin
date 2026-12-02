# Rule 4, write parity: every command of dev/parity/write_commands.exs, by
# one actor per permission pattern, on a target in the actor's scope and one
# outside it, each on fresh clones of both twins: master's Hasura on twin A
# and the Ash action on twin B must accept or reject alike and leave the same
# rows in every table (generated ids and timestamps normalised), edit history,
# recorded_by and soft-delete columns included. Changes are read from capture
# triggers installed in the clone template (church_admin_probe), never in the
# snapshot itself; twin A and B are restored from church_admin_snapshot at
# the end. Run through dev/parity/check.sh write; the configured database is
# twin B:
#
#   mix run --no-start dev/parity/write_parity.exs --hasura-url URL \
#     --admin-secret S --out OUT.csv --twin-a-port P --twin-b-port P \
#     --master-ref REF --repo-root DIR [--command NAME]... [--uid UID]...
#
# Only a run without --command and --uid fails on stale expected differences.
# Exits 0, 1 or 2 (see ChurchAdmin.Dev.Parity.Gate), or 64 before probing when
# a --command or --uid matches nothing.

defmodule ChurchAdmin.Parity.WriteParity do
  alias ChurchAdmin.Authz.ActorLoader
  alias ChurchAdmin.Dev.Parity.{Difference, Gate, ProbeGrants, WriteDelta}
  alias ChurchAdmin.Parity.WriteCommands

  @flagged_roots %{
    person: "persons",
    family: "families",
    service: "services",
    class: "classes",
    group: "groups",
    area: "areas",
    street: "streets",
    store: "stores"
  }

  @usage_exit_code 64

  @capture_sql [
    "create schema parity_capture",
    """
    create table parity_capture.changes (
      seq bigserial primary key, tbl text not null, op text not null, old jsonb, new jsonb)
    """,
    """
    create function parity_capture.record() returns trigger language plpgsql as $$
    begin
      insert into parity_capture.changes (tbl, op, old, new)
      values (tg_table_schema || '.' || tg_table_name, tg_op,
              case when tg_op <> 'INSERT' then to_jsonb(old) end,
              case when tg_op <> 'DELETE' then to_jsonb(new) end);
      return null;
    end $$
    """
  ]

  @tables_sql """
  select n.nspname || '.' || c.relname,
         array(select a.attname::text from pg_attribute a
               where a.attrelid = c.oid and a.attnum > 0 and not a.attisdropped order by a.attnum),
         array(select a.attname::text from pg_index i
               join pg_attribute a on a.attrelid = i.indrelid and a.attnum = any(i.indkey)
               where i.indrelid = c.oid and i.indisprimary order by a.attname)
  from pg_class c join pg_namespace n on n.oid = c.relnamespace
  where c.relkind in ('r', 'p') and not c.relispartition
    and n.nspname not in ('pg_catalog', 'information_schema', 'hdb_catalog', 'cron',
                          'topology', 'parity_capture')
    and n.nspname not like 'pg\\_%' and n.nspname not like '\\_timescaledb%'
    and n.nspname not like 'timescaledb%'
    and not exists (select from pg_depend d
                    where d.classid = 'pg_class'::regclass and d.objid = c.oid and d.deptype = 'e')
  """

  def run(argv) do
    {opts, _rest} =
      OptionParser.parse!(argv,
        strict: [
          hasura_url: :string,
          admin_secret: :string,
          out: :string,
          twin_a_port: :integer,
          twin_b_port: :integer,
          master_ref: :string,
          repo_root: :string,
          command: :keep,
          uid: :keep
        ]
      )

    requested_commands = Keyword.get_values(opts, :command)
    requested_uids = Keyword.get_values(opts, :uid)

    case unmatched_selectors(requested_commands, requested_uids) do
      [] ->
        probe_and_judge(opts, requested_commands, requested_uids)

      unmatched ->
        IO.puts(:stderr, "no command or user matches #{Enum.join(unmatched, ", ")}")
        @usage_exit_code
    end
  end

  defp unmatched_selectors(requested_commands, requested_uids) do
    known_commands = Enum.map(WriteCommands.commands(), & &1.name)

    %{rows: rows} =
      ChurchAdmin.Repo.query!(
        "select uid::text from auth.users_data where uid::text = any($1)",
        [requested_uids]
      )

    known_uids = List.flatten(rows)

    for(command <- requested_commands, command not in known_commands, do: "--command #{command}") ++
      for uid <- requested_uids, uid not in known_uids, do: "--uid #{uid}"
  end

  defp probe_and_judge(opts, requested_commands, requested_uids) do
    ctx = %{
      hasura: %{
        url: Keyword.fetch!(opts, :hasura_url),
        secret: Keyword.fetch!(opts, :admin_secret)
      },
      twins: %{
        a: twin_connection_options(Keyword.fetch!(opts, :twin_a_port)),
        b: twin_connection_options(Keyword.fetch!(opts, :twin_b_port))
      },
      documents:
        master_documents(Keyword.fetch!(opts, :repo_root), Keyword.fetch!(opts, :master_ref))
    }

    commands =
      Enum.filter(
        WriteCommands.commands(),
        &(requested_commands == [] or &1.name in requested_commands)
      )

    actors = actor_patterns(requested_uids)
    targets = Map.new(actors, fn {uid, _label, _pattern} -> {uid, targets_for(ctx, uid)} end)

    {keys, columns} = prepare_probe_templates(ctx)

    probes =
      for {uid, actor_label, pattern} <- actors,
          command <- commands,
          {grant, label} <- ProbeGrants.variants(command[:grant], pattern, actor_label),
          {scope, target} <- probe_targets(command.target, targets[uid]),
          do: %{
            uid: uid,
            label: label,
            grant: grant,
            command: command,
            scope: scope,
            target: target
          }

    IO.puts(
      "#{length(probes)} probes: #{length(actors)} actor patterns x #{length(commands)} commands" <>
        ", with permission variants"
    )

    results =
      try do
        probes
        |> Enum.with_index(1)
        |> Enum.map(fn {probe, index} ->
          if rem(index, 25) == 0, do: IO.puts("probe #{index}/#{length(probes)}")
          run_probe(ctx, probe, keys, columns)
        end)
      after
        restore_snapshots(ctx)
      end

    out = Keyword.fetch!(opts, :out)
    write_outcomes(results, String.replace_suffix(out, ".csv", "") <> "-outcomes.csv")
    harness_errors = Enum.filter(results, &harness_error?/1)
    effective = Enum.count(results, &effective?/1)

    IO.puts(
      "#{Enum.sum(Enum.map(results, & &1.hasura_rows))} changed rows written by Hasura compared; " <>
        "#{effective} probes accepted by both twins with an effect"
    )

    differences =
      Enum.flat_map(results, & &1.differences) ++
        if requested_uids == [], do: vacuous_commands(commands, results), else: []

    entries = __DIR__ |> Path.join("expected_differences.exs") |> Gate.load_entries!()
    full_run? = requested_commands == [] and requested_uids == []

    code =
      differences
      |> Gate.verdict(entries, rules: ["write"], full_run?: full_run?)
      |> Gate.report!(out)

    if harness_errors == [] do
      code
    else
      for result <- harness_errors do
        IO.puts(
          "harness error: #{result.command} #{result.label} #{result.scope}: " <>
            "hasura=#{inspect(result.hasura)} ash=#{inspect(result.ash)}"
        )
      end

      Gate.harness_failure_exit_code()
    end
  end

  defp harness_error?(result),
    do: elem(result.hasura, 0) == :harness_error or elem(result.ash, 0) == :harness_error

  defp effective?(result),
    do:
      elem(result.hasura, 0) == :accepted and elem(result.ash, 0) == :accepted and
        result.hasura_rows > 0 and result.ash_rows > 0

  defp vacuous_commands(commands, results) do
    for command <- commands,
        not Enum.any?(results, &(&1.command == command.name and effective?(&1))) do
      %Difference{
        rule: "write",
        subject: command.name,
        kind: "vacuous_command",
        detail: "no probe was accepted by both twins and changed a row"
      }
    end
  end

  defp write_outcomes(results, path) do
    header =
      ~w(command actor scope target hasura hasura_detail ash ash_detail hasura_rows ash_rows)

    rows =
      for result <- results do
        {hasura, hasura_detail} = result.hasura
        {ash, ash_detail} = result.ash

        [
          result.command,
          result.label,
          result.scope,
          inspect(result.target),
          hasura,
          hasura_detail,
          ash,
          ash_detail,
          result.hasura_rows,
          result.ash_rows
        ]
      end

    lines = for row <- [header | rows], do: Enum.map_join(row, ",", &csv_field/1)
    File.write!(path, Enum.join(lines, "\n") <> "\n")
  end

  defp csv_field(value) do
    value = to_string(value)

    if String.contains?(value, [",", "\"", "\n"]),
      do: ~s("#{String.replace(value, "\"", "\"\"")}"),
      else: value
  end

  defp twin_connection_options(port) do
    config = ChurchAdmin.Repo.config()

    [
      hostname: Keyword.get(config, :hostname, "localhost"),
      port: port,
      username: Keyword.fetch!(config, :username),
      password: Keyword.fetch!(config, :password)
    ]
  end

  defp with_connection(options, database, fun) do
    {:ok, conn} = Postgrex.start_link([database: database, pool_size: 1] ++ options)

    try do
      fun.(conn)
    after
      GenServer.stop(conn)
    end
  end

  defp actor_patterns(requested_uids) do
    %{rows: rows} =
      ChurchAdmin.Repo.query!("""
      select u.uid::text,
             case when exists (select from auth.users_permissions p
                               where p.uid = u.uid and p.permission = 'approved')
                  then 'approved' else 'unapproved' end || '/' || u.user_type,
             coalesce((select string_agg(permission, ' ' order by permission)
                       from auth.users_permissions p where p.uid = u.uid), '') || ' | ' ||
             coalesce((select string_agg(shape, ' ' order by shape) from (
                select concat_ws(',',
                  case when g.admin_on_service is not null then 'service'
                       when g.admin_on_group is not null then 'group' else 'area' end,
                  case when g.service_study_year is not null then 'year' end,
                  case when g.service_gender is not null then 'gender' end,
                  case when coalesce(g.service_allow_edit, g.group_allow_edit, g.area_allow_edit) then 'edit' end,
                  case when coalesce(g.service_admin_on_users, g.group_admin_on_users, g.area_admin_on_users) then 'users' end,
                  case when g.service_write_related_families or g.group_write_related_families then 'related' end,
                  case when coalesce(g.service_allow_record_attendance, g.group_allow_record_attendance) then 'attendance' end,
                  case when coalesce(g.service_allow_record_servants_attendance, g.group_allow_record_servants_attendance) then 'servants' end,
                  case when coalesce(g.service_allow_export, g.group_allow_export, g.area_allow_export) then 'export' end
                ) as shape
                from auth.users_admin_on g where g.uid = u.uid) shapes), '')
      from auth.users_data u
      order by u.uid
      """)

    rows
    |> one_actor_per_pattern_unless_named(requested_uids)
    |> Enum.map(fn [uid, class, pattern] -> {uid, "#{class}:#{uid}", pattern} end)
  end

  defp one_actor_per_pattern_unless_named(rows, []),
    do: Enum.uniq_by(rows, fn [_uid, _class, pattern] -> pattern end)

  defp one_actor_per_pattern_unless_named(rows, requested_uids),
    do: Enum.filter(rows, fn [uid | _] -> uid in requested_uids end)

  defp targets_for(ctx, uid) do
    flagged =
      Map.new(@flagged_roots, fn {kind, root} ->
        rows =
          hasura!(ctx.hasura, uid, "{ rows: #{root}(orderBy: [{id: ASC}]) { id userCanEdit } }")

        editable = for %{"id" => id, "userCanEdit" => true} <- rows, do: id
        visible = Enum.map(rows, & &1["id"])
        {kind, %{editable: editable, visible: visible, all: all_ids(root)}}
      end)

    editable_persons = MapSet.new(flagged.person.editable)
    visible_attendance = hasura_ids(ctx.hasura, uid, "historyAttendanceHistory")
    visible_meetings = hasura_ids(ctx.hasura, uid, "historyMeetings")
    editable_families = MapSet.new(flagged.family.editable)

    Map.merge(flagged, %{
      kodas:
        split_by(
          sql_pairs("select id::text, person_id::text from history.kodas_history"),
          editable_persons
        ),
      attendance:
        split_by(
          Enum.map(all_ids("history.attendance_history"), &{&1, &1}),
          MapSet.new(visible_attendance)
        ),
      overridden_family:
        split_by(
          sql_pairs("select family_id::text, family_id::text from public.data_check_overrides"),
          editable_families
        ),
      attendee: attendee_targets(visible_meetings)
    })
  end

  defp attendee_targets(visible_meetings) do
    visible = MapSet.new(visible_meetings)

    roster =
      sql_pairs(
        "select meeting_id::text, person_id::text from history.meeting_roster where not as_servant"
      )

    pick = fn in_visible? ->
      Enum.find_value(roster, fn {meeting, person} ->
        if MapSet.member?(visible, meeting) == in_visible?,
          do: %{meeting_id: meeting, person_id: person}
      end)
    end

    %{in_scope: pick.(true), out_of_scope: pick.(false)}
  end

  defp split_by(pairs, in_scope_set) do
    %{
      in_scope: Enum.find_value(pairs, fn {id, owner} -> if owner in in_scope_set, do: id end),
      out_of_scope:
        Enum.find_value(pairs, fn {id, owner} -> if owner not in in_scope_set, do: id end)
    }
  end

  defp probe_targets(:none, _targets), do: [{"none", nil}]

  defp probe_targets(kind, targets) do
    scoped =
      case Map.fetch!(targets, kind) do
        %{in_scope: in_scope, out_of_scope: out_of_scope} ->
          [{"in_scope", in_scope}, {"out_of_scope", out_of_scope}]

        %{editable: editable, visible: visible, all: all} ->
          out_of_scope =
            Enum.find(visible, &(&1 not in editable)) || Enum.find(all, &(&1 not in editable))

          [{"in_scope", List.first(editable)}, {"out_of_scope", out_of_scope}]
      end

    Enum.reject(scoped, fn {_scope, target} -> is_nil(target) end)
  end

  defp all_ids(root) do
    table = if String.contains?(root, "."), do: root, else: "public.#{root}"
    %{rows: rows} = ChurchAdmin.Repo.query!("select id::text from #{table} order by id")
    List.flatten(rows)
  end

  defp sql_pairs(sql) do
    %{rows: rows} = ChurchAdmin.Repo.query!(sql <> " order by 1")
    Enum.map(rows, &List.to_tuple/1)
  end

  defp hasura_ids(hasura, uid, root),
    do:
      hasura
      |> hasura!(uid, "{ rows: #{root}(orderBy: [{id: ASC}]) { id } }")
      |> Enum.map(& &1["id"])

  defp prepare_probe_templates(ctx) do
    tables =
      for twin <- [:a, :b], into: %{} do
        with_connection(ctx.twins[twin], "postgres", fn conn ->
          Postgrex.query!(conn, "drop database if exists church_admin_probe", [])

          Postgrex.query!(
            conn,
            "create database church_admin_probe template church_admin_snapshot strategy file_copy",
            []
          )
        end)

        tables =
          with_connection(ctx.twins[twin], "church_admin_probe", fn conn ->
            %{rows: rows} = Postgrex.query!(conn, @tables_sql, [])
            Enum.each(@capture_sql, &Postgrex.query!(conn, &1, []))

            for [table, _columns, _keys] <- rows do
              Postgrex.query!(
                conn,
                "create trigger zz_parity_capture after insert or update or delete on " <>
                  "#{quote_table(table)} for each row execute function parity_capture.record()",
                []
              )
            end

            rows
          end)

        {twin, Map.new(tables, fn [table, columns, keys] -> {table, {columns, keys}} end)}
      end

    keys =
      for twin <- [:a, :b],
          {table, {_columns, keys}} <- tables[twin],
          keys != [],
          into: %{},
          do: {table, keys}

    columns =
      for {table, {a_columns, _}} <- tables.a,
          {b_columns, _} = Map.get(tables.b, table, {nil, nil}),
          b_columns != nil,
          into: %{},
          do: {table, Enum.filter(a_columns, &(&1 in b_columns))}

    {keys, columns}
  end

  defp quote_table(table) do
    [schema, name] = String.split(table, ".", parts: 2)
    ~s("#{schema}"."#{name}")
  end

  defp reset_twins(ctx, template) do
    :ok = ChurchAdmin.Repo.stop()

    for twin <- [:a, :b] do
      with_connection(ctx.twins[twin], "postgres", fn conn ->
        Postgrex.query!(conn, "drop database if exists church_admin with (force)", [])

        Postgrex.query!(
          conn,
          "create database church_admin template #{template} strategy file_copy",
          []
        )
      end)
    end

    {:ok, _repo} = ChurchAdmin.Repo.start_link()
    await_hasura(ctx.hasura, 50)
  end

  defp restore_snapshots(ctx), do: reset_twins(ctx, "church_admin_snapshot")

  defp await_hasura(_hasura, 0), do: raise("Hasura did not reconnect to the reset twin A")

  defp await_hasura(hasura, attempts) do
    case post(hasura, :admin, "{ rows: studyYears(limit: 1) { name } }") do
      {:ok, %{"data" => %{"rows" => _}}} ->
        :ok

      _not_yet ->
        Process.sleep(200)
        await_hasura(hasura, attempts - 1)
    end
  end

  defp run_probe(ctx, probe, keys, columns) do
    case attempt_probe(ctx, probe, keys, columns) do
      %{hasura: {:harness_error, "transport " <> _}} -> attempt_probe(ctx, probe, keys, columns)
      result -> result
    end
  end

  defp attempt_probe(ctx, probe, keys, columns) do
    reset_twins(ctx, "church_admin_probe")
    grant_on_both_twins(ctx, probe)
    since = DateTime.add(DateTime.utc_now(), -1, :second)
    probe_ctx = %{target: probe.target, uid: probe.uid}

    hasura_answer = run_hasura(ctx, probe, probe_ctx)
    ash_outcome = run_ash(probe, probe_ctx)
    window = {since, DateTime.add(DateTime.utc_now(), 1, :second)}

    hasura_delta = delta(ctx.twins.a, keys, columns, window)
    ash_delta = delta(ctx.twins.b, keys, columns, window)
    hasura_outcome = accepted_if_written(hasura_answer, hasura_delta)

    row_differences =
      for difference <- WriteDelta.compare(hasura_delta, ash_delta) do
        to_difference(
          probe,
          difference.kind,
          "#{probe.scope}|#{difference.key}",
          difference.detail
        )
      end

    %{
      command: probe.command.name,
      label: probe.label,
      scope: probe.scope,
      target: probe.target,
      hasura: hasura_outcome,
      ash: ash_outcome,
      hasura_rows: length(hasura_delta),
      ash_rows: length(ash_delta),
      differences: outcome_differences(probe, hasura_outcome, ash_outcome) ++ row_differences
    }
  end

  defp grant_on_both_twins(_ctx, %{grant: nil}), do: :ok

  defp grant_on_both_twins(ctx, %{grant: permission, uid: uid}) do
    for twin <- [:a, :b] do
      with_connection(ctx.twins[twin], "church_admin", fn conn ->
        Postgrex.query!(
          conn,
          "insert into auth.users_permissions (uid, permission) values ($1::text::uuid, $2) " <>
            "on conflict do nothing",
          [uid, permission]
        )

        Postgrex.query!(conn, "delete from parity_capture.changes", [])
      end)
    end

    :ok
  end

  # Master's soft-delete triggers turn a by-pk delete into an update and cancel
  # the delete, so Hasura answers null for a row it did soft-delete.
  defp accepted_if_written({:ignored, _detail}, [_change | _]),
    do: {:accepted, "answered null after writing rows"}

  defp accepted_if_written(outcome, _delta), do: outcome

  defp outcome_differences(_probe, {:harness_error, _}, _ash), do: []
  defp outcome_differences(_probe, _hasura, {:harness_error, _}), do: []

  defp outcome_differences(probe, {hasura, hasura_detail}, {ash, ash_detail}) do
    case {hasura, decision(ash)} do
      {same, same} ->
        []

      {:ignored, :rejected} ->
        [
          outcome_difference(
            probe,
            "hasura_ignores_ash_rejects",
            hasura,
            hasura_detail,
            ash,
            ash_detail
          )
        ]

      _different ->
        [outcome_difference(probe, "outcome_differs", hasura, hasura_detail, ash, ash_detail)]
    end
  end

  defp decision(:forbidden), do: :rejected
  defp decision(:ignored), do: :rejected
  defp decision(outcome), do: outcome

  defp outcome_difference(probe, kind, hasura, hasura_detail, ash, ash_detail),
    do:
      to_difference(
        probe,
        kind,
        probe.scope,
        "hasura=#{hasura} #{hasura_detail} ash=#{ash} #{ash_detail}"
      )

  defp to_difference(probe, kind, key, detail),
    do: %Difference{
      rule: "write",
      subject: probe.command.name,
      kind: kind,
      key: key,
      user: probe.label,
      detail: String.slice(detail, 0, 2000)
    }

  defp run_hasura(ctx, probe, probe_ctx) do
    {folder, operation} = probe.command.document
    document = Map.fetch!(ctx.documents, {folder, operation})
    %{variables: variables_for} = probe.command
    variables = variables_for.(probe_ctx)

    case post(ctx.hasura, probe.uid, document, variables, operation) do
      {:ok, %{"errors" => errors}} ->
        {hasura_error_kind(errors), Enum.map_join(errors, "; ", &hasura_error_text/1)}

      {:ok, %{"data" => data}} when map_size(data) > 0 ->
        if Enum.all?(data, fn {_field, value} -> is_nil(value) end),
          do: {:ignored, "every root field returned null"},
          else: {:accepted, ""}

      {:ok, body} ->
        {:harness_error, "unexpected body #{inspect(body)}"}

      {:transport_error, message} ->
        {:harness_error, "transport " <> message}
    end
  end

  @hasura_harness_codes ~w(validation-failed parse-failed bad-request)

  defp hasura_error_text(error) do
    internal = get_in(error, ["extensions", "internal", "error", "message"])
    [error["message"], internal] |> Enum.reject(&is_nil/1) |> Enum.join(": ")
  end

  defp hasura_error_kind(errors) do
    if Enum.any?(errors, &(get_in(&1, ["extensions", "code"]) in @hasura_harness_codes)),
      do: :harness_error,
      else: :rejected
  end

  defp run_ash(probe, probe_ctx) do
    actor = ActorLoader.load(probe.uid)
    %{ash: run_action} = probe.command

    case probe_ctx |> Map.put(:actor, actor) |> run_action.() do
      {:error, error} -> ash_error_outcome(Ash.Error.to_error_class(error))
      :ok -> {:accepted, ""}
      {:ok, _result} -> {:accepted, ""}
    end
  rescue
    error -> {:harness_error, "raised " <> first_line(Exception.message(error))}
  end

  defp ash_error_outcome(%Ash.Error.Forbidden{} = error),
    do: {:forbidden, first_line(Exception.message(error))}

  defp ash_error_outcome(%Ash.Error.Invalid{} = error),
    do: {:rejected, first_line(Exception.message(error))}

  defp ash_error_outcome(error), do: {:harness_error, first_line(Exception.message(error))}

  defp first_line(message),
    do: message |> String.split("\n", trim: true) |> Enum.take(3) |> Enum.join(" ")

  defp delta(twin, keys, columns, {since, until}) do
    changes =
      with_connection(twin, "church_admin", fn conn ->
        %{rows: rows} =
          Postgrex.query!(
            conn,
            "select tbl, op, old, new from parity_capture.changes order by seq",
            []
          )

        Enum.map(rows, fn [table, op, old, new] -> %{table: table, op: op, old: old, new: new} end)
      end)

    changes
    |> WriteDelta.net(keys)
    |> WriteDelta.normalize(since: since, until: until, columns: columns)
  end

  defp hasura!(hasura, uid, document) do
    case post(hasura, uid, document) do
      {:ok, %{"data" => %{"rows" => rows}}} -> rows
      body -> raise "Hasura failed for #{uid}: #{inspect(body)}"
    end
  end

  defp post(hasura, uid, document, variables \\ %{}, operation \\ nil) do
    headers =
      case uid do
        :admin ->
          [{"x-hasura-admin-secret", hasura.secret}]

        uid ->
          [
            {"x-hasura-admin-secret", hasura.secret},
            {"x-hasura-role", "user"},
            {"x-hasura-user-id", uid}
          ]
      end

    body =
      %{query: document, variables: variables}
      |> then(&if(operation, do: Map.put(&1, :operationName, operation), else: &1))

    case Req.post(hasura.url,
           json: body,
           headers: headers,
           receive_timeout: 120_000,
           retry: false
         ) do
      {:ok, %{status: 200, body: body}} -> {:ok, body}
      {:ok, response} -> {:transport_error, "HTTP #{response.status}: #{inspect(response.body)}"}
      {:error, error} -> {:transport_error, Exception.message(error)}
    end
  end

  defp master_documents(repo_root, master_ref) do
    prefix = "client/lib/src/core/services/database/gql_definintions/"

    listing =
      git(repo_root, [
        "ls-tree",
        "-r",
        "--name-only",
        master_ref,
        "client/lib"
      ])

    sources =
      listing
      |> String.split("\n", trim: true)
      |> Enum.filter(&client_document?/1)
      |> Map.new(fn path ->
        {path, git(repo_root, ["show", "#{master_ref}:#{path}"])}
      end)

    fragments =
      for {_path, text} <- sources, {name, body} <- definitions(text, "fragment"), into: %{} do
        {name, body}
      end

    for {path, text} <- sources,
        String.starts_with?(path, prefix),
        {operation, body} <- definitions(text, "mutation"),
        into: %{} do
      folder = path |> String.replace_prefix(prefix, "") |> Path.dirname()
      {{folder, operation}, Enum.join([body | used_fragments(body, fragments)], "\n")}
    end
  end

  defp client_document?(path),
    do:
      (String.ends_with?(path, ".gql") or String.ends_with?(path, ".graphql")) and
        not String.ends_with?(path, "schema.graphql")

  defp git(repo_root, args) do
    {output, 0} = System.cmd("git", ["-C", repo_root | args], env: %{"DB_PASSWORD" => nil})
    output
  end

  defp definitions(text, keyword) do
    ~r/^#{keyword}\s+(\w+)/m
    |> Regex.scan(text, return: :index, capture: :all)
    |> Enum.map(fn [{start, _}, {name_start, name_length}] ->
      {binary_part(text, name_start, name_length), balanced_block(text, start)}
    end)
  end

  defp balanced_block(text, start) do
    rest = binary_part(text, start, byte_size(text) - start)

    {length, _depth, _parens} =
      rest
      |> String.graphemes()
      |> Enum.reduce_while({0, 0, 0}, fn char, {length, depth, parens} ->
        length = length + byte_size(char)

        case {char, depth, parens} do
          {"(", _, _} -> {:cont, {length, depth, parens + 1}}
          {")", _, _} -> {:cont, {length, depth, parens - 1}}
          {"{", _, _} -> {:cont, {length, depth + 1, parens}}
          {"}", 1, 0} -> {:halt, {length, 0, 0}}
          {"}", _, _} -> {:cont, {length, depth - 1, parens}}
          _other -> {:cont, {length, depth, parens}}
        end
      end)

    binary_part(rest, 0, length)
  end

  defp used_fragments(body, fragments) do
    body
    |> fragment_names(fragments, MapSet.new())
    |> Enum.sort()
    |> Enum.map(&Map.fetch!(fragments, &1))
  end

  defp fragment_names(body, fragments, found) do
    ~r/\.\.\.\s*(\w+)/
    |> Regex.scan(body, capture: :all_but_first)
    |> List.flatten()
    |> Enum.filter(&Map.has_key?(fragments, &1))
    |> Enum.reduce(found, fn name, found ->
      if MapSet.member?(found, name),
        do: found,
        else: fragment_names(Map.fetch!(fragments, name), fragments, MapSet.put(found, name))
    end)
  end
end

try do
  Code.require_file("write_commands.exs", __DIR__)
  Logger.configure(level: :warning)
  {:ok, _apps} = Application.ensure_all_started([:postgrex, :ecto_sql, :req])
  {:ok, _repo} = ChurchAdmin.Repo.start_link()

  System.argv() |> ChurchAdmin.Parity.WriteParity.run() |> System.halt()
rescue
  error ->
    IO.puts(:stderr, Exception.format(:error, error, __STACKTRACE__))
    System.halt(ChurchAdmin.Dev.Parity.Gate.harness_failure_exit_code())
catch
  kind, reason ->
    IO.puts(:stderr, Exception.format(kind, reason, __STACKTRACE__))
    System.halt(ChurchAdmin.Dev.Parity.Gate.harness_failure_exit_code())
end
