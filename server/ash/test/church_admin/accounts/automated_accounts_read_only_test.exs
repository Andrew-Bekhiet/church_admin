defmodule ChurchAdmin.Accounts.AutomatedAccountsReadOnlyTest do
  use ChurchAdmin.AccountsCase, async: false

  import Ash.Expr

  alias ChurchAdmin.Accounts.{Invitation, ScopeGrant, User, UserPermission}
  alias ChurchAdmin.Authz.Actor
  alias ChurchAdmin.Errors.Codes
  alias ChurchAdmin.PersonWrites

  setup do
    manager = user_with!()

    {:ok,
     manager: manager,
     actor: actor_for(manager),
     bot: fingerprint_bot(),
     human: Factory.user!(),
     service: Factory.service!()}
  end

  defp fingerprint_bot do
    User
    |> Ash.Query.do_filter(expr(user_type == "fingerprint_bot"))
    |> Ash.read_one!(authorize?: false)
  end

  defp in_days(days), do: DateTime.add(DateTime.utc_now(), days, :day)

  defp can_manage?(user, actor) do
    User
    |> Ash.Query.do_filter(expr(uid == ^user.uid))
    |> Ash.Query.load(:current_user_can_manage_this_user)
    |> Ash.read_one!(actor: actor)
    |> Map.fetch!(:current_user_can_manage_this_user)
  end

  defp grant_permission(user, permission, actor) do
    UserPermission
    |> Ash.Changeset.for_create(:create, %{uid: user.uid, permission: permission}, actor: actor)
    |> Ash.create()
  end

  defp revoke_permission(user, permission, actor) do
    UserPermission
    |> Ash.get!(%{uid: user.uid, permission: permission}, authorize?: false)
    |> Ash.Changeset.for_destroy(:destroy, %{}, actor: actor)
    |> Ash.destroy()
  end

  defp grant_service_scope(user, service, actor) do
    ScopeGrant
    |> Ash.Changeset.for_create(
      :create,
      %{uid: user.uid, admin_on_service: service.id, service_allow_edit: true},
      actor: actor
    )
    |> Ash.create()
  end

  defp revoke_scope(grant, actor) do
    grant |> Ash.Changeset.for_destroy(:destroy, %{}, actor: actor) |> Ash.destroy()
  end

  describe "the user row" do
    test "a user manager may not rename or re-email an automated account", ctx do
      assert codes(Accounts.update_user(ctx.bot, %{name: "Renamed bot"}, actor: ctx.actor)) ==
               ["forbidden"]

      assert reload!(ctx.bot).name == ctx.bot.name
      assert {:ok, _} = Accounts.update_user(ctx.human, %{name: "Renamed"}, actor: ctx.actor)
    end

    test "an automated account may not rename itself", ctx do
      assert codes(Accounts.update_user(ctx.bot, %{name: "Self"}, actor: actor_for(ctx.bot))) ==
               ["forbidden"]
    end

    test "permissions and scopes of an automated account cannot be replaced", ctx do
      assert codes(
               Accounts.update_user_permissions(ctx.bot, %{permissions: ["approved"]},
                 actor: ctx.actor
               )
             ) == ["forbidden"]

      assert permission_names(ctx.bot) == []
    end

    test "an automated account is neither approved nor unapproved by a user manager", ctx do
      assert codes(Accounts.approve_user(ctx.bot, actor: ctx.actor)) == ["forbidden"]
      assert codes(Accounts.unapprove_user(ctx.bot, actor: ctx.actor)) == ["forbidden"]
    end

    test "currentUserCanManageThisUser is false on an automated account, even for the system",
         ctx do
      refute can_manage?(ctx.bot, ctx.actor)
      refute can_manage?(ctx.bot, Actor.system())
      assert can_manage?(ctx.human, ctx.actor)
    end
  end

  describe "permissions" do
    test "are neither granted to nor revoked from an automated account", ctx do
      assert codes(grant_permission(ctx.bot, "readAllData", ctx.actor)) == ["forbidden"]

      Factory.permissions!(ctx.bot, ["readAllData"])
      assert codes(revoke_permission(ctx.bot, "readAllData", ctx.actor)) == ["forbidden"]
      assert permission_names(ctx.bot) == ["readAllData"]
    end

    test "are granted to and revoked from a human", ctx do
      assert {:ok, _} = grant_permission(ctx.human, "readAllData", ctx.actor)
      assert :ok = revoke_permission(ctx.human, "readAllData", ctx.actor)
    end
  end

  describe "scopes" do
    test "are neither granted to nor revoked from an automated account", ctx do
      assert codes(grant_service_scope(ctx.bot, ctx.service, ctx.actor)) == ["forbidden"]

      grant = Factory.grant!(ctx.bot, :service, ctx.service.id, edit?: true)
      assert codes(revoke_scope(grant, ctx.actor)) == ["forbidden"]
      assert {:ok, _} = Ash.get(ScopeGrant, grant.permission_id, authorize?: false)
    end

    test "are granted to and revoked from a human", ctx do
      assert {:ok, grant} = grant_service_scope(ctx.human, ctx.service, ctx.actor)
      assert :ok = revoke_scope(grant, ctx.actor)
    end
  end

  describe "invitations" do
    test "an automated account cannot be invited", ctx do
      assert codes(
               Accounts.create_invitation(%{user_uid: ctx.bot.uid, expires_at: in_days(7)},
                 actor: ctx.actor
               )
             ) == ["forbidden"]
    end

    test "an automated account's existing invitation still gets a new expiry, as on master",
         ctx do
      invitation =
        Ash.Seed.seed!(Invitation, %{
          user_uid: ctx.bot.uid,
          created_by: ctx.manager.uid,
          code: "BOTS-BOTS-BOTS",
          expires_at: in_days(3)
        })

      assert {:ok, _} =
               Accounts.update_invitation_expiry(invitation, %{expires_at: in_days(5)},
                 actor: ctx.actor
               )
    end
  end

  describe "the person linked to a user" do
    setup do
      {:ok, family: Factory.family!(), system: Actor.system()}
    end

    test "cannot become an automated account's", ctx do
      person = Factory.person!(family_id: ctx.family.id)

      assert PersonWrites.update_person(ctx.actor, person.id, %{uid: ctx.bot.uid}) ==
               {:error, Codes.person_user_link_not_permitted()}

      assert {:ok, _} = PersonWrites.update_person(ctx.actor, person.id, %{uid: ctx.human.uid})
    end

    test "stays unwritable while an automated account holds it, except to unlink it", ctx do
      person = Factory.person!(family_id: ctx.family.id, uid: ctx.bot.uid)

      assert PersonWrites.update_person(ctx.actor, person.id, %{notes: "edited"}) ==
               {:error, Codes.person_user_link_not_permitted()}

      assert {:ok, _} = PersonWrites.update_person(ctx.actor, person.id, %{uid: nil})
    end

    test "the system actor links it freely", ctx do
      person = Factory.person!(family_id: ctx.family.id)

      assert {:ok, _} = PersonWrites.update_person(ctx.system, person.id, %{uid: ctx.bot.uid})
    end
  end
end
