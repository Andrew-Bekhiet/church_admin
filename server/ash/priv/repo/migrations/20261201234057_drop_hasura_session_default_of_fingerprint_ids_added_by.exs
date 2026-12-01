defmodule ChurchAdmin.Repo.Migrations.DropHasuraSessionDefaultOfFingerprintIdsAddedBy do
  use Ecto.Migration

  def up do
    execute "alter table public.persons_fingerprint_ids alter column added_by drop default"
  end

  def down do
    execute """
    alter table public.persons_fingerprint_ids
    alter column added_by
    set default ((current_setting('hasura.user', true)::json ->> 'x-hasura-user-id')::uuid)
    """
  end
end
