defmodule ChurchAdmin.Repo.DropHasuraEventTriggersTest do
  use ChurchAdmin.DataCase, async: false

  alias ChurchAdmin.Repo

  @migration_glob "priv/repo/migrations/*_drop_hasura_event_triggers.exs"

  defp triggers_on_roll_runs do
    %{rows: rows} =
      Repo.query!("""
      select tgname from pg_trigger
      where tgrelid = 'operations.study_year_roll_runs'::regclass and not tgisinternal
      order by tgname
      """)

    List.flatten(rows)
  end

  defp hasura_notify_functions do
    %{rows: rows} =
      Repo.query!("""
      select p.proname from pg_proc p join pg_namespace n on n.oid = p.pronamespace
      where n.nspname = 'hdb_catalog'
      """)

    List.flatten(rows)
  end

  setup do
    Repo.query!("create schema hdb_catalog")
    Repo.query!("create table hdb_catalog.event_log (id bigserial primary key, payload jsonb)")

    Repo.query!("""
    create function hdb_catalog."notify_hasura_notify_study_year_roll_failure_INSERT"()
    returns trigger language plpgsql as $$
    begin insert into hdb_catalog.event_log (payload) values (to_jsonb(new)); return null; end $$
    """)

    Repo.query!("""
    create trigger "notify_hasura_notify_study_year_roll_failure_INSERT"
    after insert on operations.study_year_roll_runs for each row
    execute function hdb_catalog."notify_hasura_notify_study_year_roll_failure_INSERT"()
    """)

    Repo.query!(
      "create function hdb_catalog.kept_helper() returns int language sql as 'select 1'"
    )

    migration = ChurchAdmin.Repo.Migrations.DropHasuraEventTriggers
    [path] = Path.wildcard(@migration_glob)
    unless Code.ensure_loaded?(migration), do: Code.require_file(path)
    Ecto.Adapters.SQL.Sandbox.mode(Repo, {:shared, self()})
    %{migration: migration}
  end

  test "drops Hasura's event triggers and their functions, keeping hdb_catalog itself", context do
    assert Ecto.Migrator.up(Repo, 99_999_999_999_999, context.migration,
             log: false,
             migration_lock: false
           ) == :ok

    assert "notify_hasura_notify_study_year_roll_failure_INSERT" not in triggers_on_roll_runs()
    assert hasura_notify_functions() == ["kept_helper"]

    assert %{rows: [[true]]} =
             Repo.query!("select to_regclass('hdb_catalog.event_log') is not null")
  end

  test "does nothing on a database Hasura never touched", context do
    Repo.query!("drop schema hdb_catalog cascade")

    assert Ecto.Migrator.up(Repo, 99_999_999_999_999, context.migration,
             log: false,
             migration_lock: false
           ) == :ok
  end
end
