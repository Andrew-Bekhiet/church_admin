defmodule ChurchAdmin.Dev.Parity.BranchCommandTest do
  use ChurchAdmin.DataCase, async: false

  alias ChurchAdmin.Authz.ActorLoader
  alias ChurchAdmin.Dev.Parity.{BranchCommand, ClientMutations}
  alias ChurchAdmin.Factory
  alias ChurchAdminWeb.Graphql.Pipeline

  @repo_root Path.expand("../../../../../..", __DIR__)
  @soft_deleted_at ~U[2026-01-01 00:00:00.000000Z]

  setup do
    Repo.query!(
      "insert into auth.permissions (name) values ('deleteData') on conflict do nothing"
    )

    manager = Factory.user!()
    Factory.permissions!(manager, ~w(approved readAllData writeAllData deleteData))

    %{
      actor: ActorLoader.load(manager.uid),
      delete_family:
        @repo_root |> ClientMutations.from_checkout() |> Map.fetch!({"families", "deleteFamily"})
    }
  end

  test "deleting an already soft-deleted family answers not found and writes nothing", ctx do
    family = Factory.family!()
    soft_delete!(family)
    edits_before = edit_count()

    assert {:rejected, "not_found" <> _detail} =
             BranchCommand.run(ctx.delete_family, "deleteFamily", %{"id" => family.id}, ctx.actor)

    assert deleted_at(family) == @soft_deleted_at
    assert edit_count() == edits_before
  end

  test "deleting a live family soft-deletes it", ctx do
    family = Factory.family!()

    assert {:accepted, ""} =
             BranchCommand.run(ctx.delete_family, "deleteFamily", %{"id" => family.id}, ctx.actor)

    assert %DateTime{} = deleted_at(family)
  end

  test "a document that raises after writing is a crash, with the write kept", ctx do
    family = Factory.family!()

    write_then_raise = fn parsed, operation, variables, actor ->
      Pipeline.run_parsed(parsed, operation, variables, actor)
      raise "the response failed after the write"
    end

    assert {:crashed, "raised the response failed after the write"} =
             BranchCommand.run(
               ctx.delete_family,
               "deleteFamily",
               %{"id" => family.id},
               ctx.actor,
               write_then_raise
             )

    assert %DateTime{} = deleted_at(family)
  end

  test "a variable the schema does not take is a harness error, not a rejection", ctx do
    family = Factory.family!()

    assert {:harness_error, _detail} =
             BranchCommand.run(
               ctx.delete_family,
               "deleteFamily",
               %{"familyId" => family.id},
               ctx.actor
             )

    assert deleted_at(family) == nil
  end

  defp soft_delete!(family) do
    Repo.query!("update public.families set deleted_at = $1 where id = $2", [
      @soft_deleted_at,
      Ecto.UUID.dump!(family.id)
    ])
  end

  defp deleted_at(family) do
    %{rows: [[deleted_at]]} =
      Repo.query!("select deleted_at from public.families where id = $1", [
        Ecto.UUID.dump!(family.id)
      ])

    deleted_at
  end

  defp edit_count do
    %{rows: [[count]]} = Repo.query!("select count(*) from history.edit_history")
    count
  end
end
