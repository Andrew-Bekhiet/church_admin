defmodule ChurchAdmin.Repo.Migrations.DropHasuraEventTriggers do
  @moduledoc """
  Hasura's event triggers (`notify_hasura_*`, installed from its metadata
  onto tables such as `operations.study_year_roll_runs`) survive adoption and
  would keep queueing every write into `hdb_catalog.event_log` after the flip.
  This drops those triggers and their functions only; `hdb_catalog` itself
  stays, and Hasura reinstalls its triggers from metadata if production rolls
  back to it, so `down` changes nothing.
  """

  use Ecto.Migration

  def up do
    execute("""
    do $$
    declare
      found record;
    begin
      for found in
        select tgname, tgrelid::regclass as relation from pg_trigger
        where tgname like 'notify_hasura_%' and not tgisinternal
      loop
        execute format('drop trigger %I on %s', found.tgname, found.relation);
      end loop;

      for found in
        select p.oid::regprocedure as function from pg_proc p
        join pg_namespace n on n.oid = p.pronamespace
        where n.nspname = 'hdb_catalog' and p.proname like 'notify_hasura_%'
      loop
        execute format('drop function %s', found.function);
      end loop;
    end $$
    """)
  end

  def down, do: :ok
end
