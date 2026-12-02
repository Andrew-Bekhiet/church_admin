defmodule ChurchAdmin.Release do
  @moduledoc """
  Operator tasks for a release, run with
  `bin/church_admin eval 'ChurchAdmin.Release.bootstrap_admin("admin@example.com")'`
  or, from a checkout, `mix church_admin.bootstrap_admin --email admin@example.com`.
  The production image runs `bin/church_admin eval 'ChurchAdmin.Release.migrate()'` before
  it starts the server.
  """

  alias ChurchAdmin.Authz.Actor
  alias ChurchAdmin.Repo.BaselineMigration
  alias ChurchAdmin.Seeds

  @doc """
  Brings the database up to date and is safe to run on every start.

  An empty database gets the frozen baseline, then the reference seed (the
  permission, study year and other enum rows the baseline schema needs), then
  every later migration. Once any migration after the baseline is recorded the
  seed is never loaded again, so rows a later migration changed stay changed.
  A database Hasura migrated never gets the seed, even when its adoption
  stopped before a later migration was recorded: its own rows win.
  A database that applied some migrations only gets the missing ones. The
  baseline replays only into a database whose `ash_schema_migrations` does not
  list it. It raises, changing nothing, on a database Hasura migrated that is
  not adopted yet (`adopt_hasura_database/1` hands it over), because replaying
  the baseline onto it would fail half way.
  """
  @spec migrate() :: :ok
  def migrate do
    :ok = load_app()

    {:ok, _result, _apps} =
      Ecto.Migrator.with_repo(ChurchAdmin.Repo, fn repo ->
        refuse_unadopted_hasura_database!(repo)
        migrate_loading_reference_seed_once(repo)
      end)

    :ok
  end

  @doc """
  Hands a database Hasura migrated (production before the flip) over to Ash,
  then applies every migration after the baseline.

  Refuses, changing nothing, unless Hasura's migration state
  (`hdb_catalog.hdb_version.cli_state`) lists exactly the baseline folders,
  none of them dirty; otherwise records those versions in
  `ash_schema_migrations`, so the baseline is never replayed onto the data.
  The reference seed is never loaded: the data already holds its rows, and
  production's own rows win. Running it again on an adopted database only
  migrates. `migrations:` replaces the app's migrations (tests).
  """
  @spec adopt_hasura_database(keyword()) :: :ok | {:error, String.t()}
  def adopt_hasura_database(opts \\ []) do
    :ok = load_app()
    migrations = Keyword.get(opts, :migrations)

    {:ok, result, _apps} =
      Ecto.Migrator.with_repo(ChurchAdmin.Repo, &adopt_then_migrate(&1, migrations))

    result
  end

  @doc """
  The versions to record as applied for a Hasura database whose migration
  state maps each applied version to whether Hasura left it dirty: all of
  them, when they are exactly `baseline_versions` and none is dirty.
  """
  @spec adoptable_versions(%{pos_integer() => boolean()}, [pos_integer()]) ::
          {:ok, [pos_integer()]} | {:error, String.t()}
  def adoptable_versions(hasura_state, baseline_versions) do
    applied = hasura_state |> Map.keys() |> MapSet.new()
    baseline = MapSet.new(baseline_versions)
    dirty = for {version, true} <- hasura_state, do: version

    cond do
      dirty != [] ->
        {:error, "Hasura left migrations dirty: #{join_sorted(dirty)}"}

      not MapSet.subset?(baseline, applied) ->
        {:error,
         "baseline migrations missing from the database: #{join_sorted(MapSet.difference(baseline, applied))}"}

      not MapSet.subset?(applied, baseline) ->
        {:error,
         "applied Hasura migrations not in the baseline: #{join_sorted(MapSet.difference(applied, baseline))}"}

      true ->
        {:ok, Enum.sort(baseline_versions)}
    end
  end

  @doc """
  Whether the reference seed still has to be loaded, given the applied migration
  versions and whether Hasura migrated the database (`hasura_migrated?:`): Hasura
  did not, and no migration after the last baseline version is among them. The
  seed is `ON CONFLICT DO NOTHING`, so repeating it after an interrupted start of
  an empty database is harmless; a Hasura database holds rows it would re-add.
  """
  @spec reference_seed_due?([pos_integer()], hasura_migrated?: boolean()) :: boolean()
  def reference_seed_due?(applied_versions, opts) do
    not Keyword.fetch!(opts, :hasura_migrated?) and
      Enum.all?(applied_versions, &(&1 <= BaselineMigration.last_version()))
  end

  @doc """
  Makes `email` the first administrator; see
  `ChurchAdmin.Accounts.Actions.BootstrapAdmin`. Pass `force?: true` to add an
  administrator while another one exists.
  """
  @spec bootstrap_admin(String.t(), keyword()) ::
          {:ok, ChurchAdmin.Accounts.User.t()} | {:error, term()}
  def bootstrap_admin(email, opts \\ []) do
    {:ok, _apps} = Application.ensure_all_started(:church_admin)

    ChurchAdmin.Accounts.bootstrap_admin(email, %{force?: Keyword.get(opts, :force?, false)},
      actor: Actor.system()
    )
  end

  defp load_app do
    case Application.load(:church_admin) do
      :ok -> :ok
      {:error, {:already_loaded, :church_admin}} -> :ok
    end
  end

  defp adopt_then_migrate(repo, migrations) do
    with {:ok, hasura_state} <- hasura_migration_state(repo),
         {:ok, versions} <- adoptable_versions(hasura_state, baseline_versions()) do
      record_as_migrated(repo, versions)
      run_later_migrations(repo, migrations)
      :ok
    end
  end

  defp run_later_migrations(repo, nil), do: Ecto.Migrator.run(repo, :up, all: true)

  defp run_later_migrations(repo, migrations),
    do: Ecto.Migrator.run(repo, migrations, :up, all: true)

  defp baseline_versions,
    do: Enum.map(BaselineMigration.folders(), &BaselineMigration.version/1)

  defp refuse_unadopted_hasura_database!(repo) do
    hasura_migrated? = hasura_migrated?(repo)
    recorded = repo |> Ecto.Migrator.migrated_versions() |> MapSet.new()
    adopted? = Enum.any?(baseline_versions(), &MapSet.member?(recorded, &1))

    if hasura_migrated? and not adopted? do
      raise "Hasura migrated this database and no baseline version is recorded: " <>
              "run ChurchAdmin.Release.adopt_hasura_database() first"
    end
  end

  defp hasura_migrated?(repo), do: match?({:ok, _state}, hasura_migration_state(repo))

  defp hasura_migration_state(repo) do
    %{rows: [[present?]]} =
      repo.query!("select to_regclass('hdb_catalog.hdb_version') is not null")

    if present? do
      %{rows: rows} =
        repo.query!("""
        select key::bigint, value::boolean
        from hdb_catalog.hdb_version, jsonb_each(cli_state -> 'migrations' -> 'default')
        """)

      {:ok, Map.new(rows, fn [version, dirty?] -> {version, dirty?} end)}
    else
      {:error, "no Hasura migration state: hdb_catalog.hdb_version does not exist"}
    end
  end

  defp record_as_migrated(repo, versions) do
    ensure_migrations_table(repo)
    source = Keyword.get(repo.config(), :migration_source, "schema_migrations")

    repo.query!(
      ~s{insert into "#{source}" (version, inserted_at) select unnest($1::bigint[]), now() } <>
        "on conflict (version) do nothing",
      [versions]
    )
  end

  # Ecto creates its migrations table the first time it lists the applied versions.
  defp ensure_migrations_table(repo) do
    Ecto.Migrator.migrated_versions(repo)
    :ok
  end

  defp join_sorted(versions), do: versions |> Enum.sort() |> Enum.join(", ")

  defp migrate_loading_reference_seed_once(repo) do
    if reference_seed_due?(Ecto.Migrator.migrated_versions(repo),
         hasura_migrated?: hasura_migrated?(repo)
       ) do
      Ecto.Migrator.run(repo, :up, to: BaselineMigration.last_version())
      Seeds.load_reference!()
    end

    Ecto.Migrator.run(repo, :up, all: true)
  end
end
