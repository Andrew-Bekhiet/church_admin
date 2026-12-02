defmodule ChurchAdmin.ReleaseTest do
  use ChurchAdmin.AccountsCase, async: false

  import Ash.Expr

  alias ChurchAdmin.Accounts.{Permission, User}
  alias ChurchAdmin.People.Person
  alias ChurchAdmin.Release
  alias ChurchAdmin.Repo.BaselineMigration

  defp all_permissions,
    do: Permission |> Ash.read!(authorize?: false) |> Enum.map(& &1.name) |> Enum.sort()

  defp user_by_email(email),
    do: User |> Ash.Query.do_filter(expr(email == ^email)) |> Ash.read_one!(authorize?: false)

  defp person_of(user),
    do: Person |> Ash.Query.do_filter(expr(uid == ^user.uid)) |> Ash.read_one!(authorize?: false)

  defp no_firebase_account do
    stub_identity_toolkit(fn _method, _body ->
      {200, %{"kind" => "identitytoolkit#GetAccountInfoResponse"}}
    end)
  end

  defp firebase_account(auth_id) do
    stub_identity_toolkit(fn
      "accounts:lookup", %{"email" => [email]} ->
        {200, %{"users" => [%{"localId" => auth_id, "email" => email}]}}

      _method, _body ->
        {200, %{}}
    end)
  end

  test "seeds an administrator with every permission and a servant person" do
    no_firebase_account()

    assert {:ok, %User{}} = Release.bootstrap_admin(" Admin@Example.com ")

    user = user_by_email("admin@example.com")
    assert user.name == "admin@example.com"
    assert user.auth_id == nil
    assert permission_names(user) == all_permissions()
    assert %Person{name: "admin@example.com", is_servant: true} = person_of(user)
  end

  test "links the Firebase account that already exists and gives it the claims" do
    firebase_account("firebase-admin")

    {:ok, user} = Release.bootstrap_admin("admin@example.com")

    assert reload!(user).auth_id == "firebase-admin"
    assert_received {:identity_toolkit, "accounts:update", body}
    assert body["emailVerified"] == true
    assert Jason.decode!(body["customAttributes"])["x-hasura-user-id"] == user.uid
  end

  test "running it again changes nothing" do
    firebase_account("firebase-admin")

    {:ok, user} = Release.bootstrap_admin("admin@example.com")
    {:ok, again} = Release.bootstrap_admin("admin@example.com")

    assert again.uid == user.uid
    assert permission_names(user) == all_permissions()
    assert person_of(user)
  end

  test "promotes a user that already has the email" do
    no_firebase_account()
    existing = Factory.user!(%{email: "admin@example.com"})

    {:ok, user} = Release.bootstrap_admin("admin@example.com")

    assert user.uid == existing.uid
    assert permission_names(existing) == all_permissions()
    assert person_of(existing)
  end

  test "refuses while another user manages all users, unless forced" do
    no_firebase_account()
    user_with!()

    assert {:error, _} = Release.bootstrap_admin("admin@example.com")
    assert user_by_email("admin@example.com") == nil

    assert {:ok, _} = Release.bootstrap_admin("admin@example.com", force?: true)
  end

  describe "adoptable_versions/2" do
    setup do
      %{baseline: Enum.map(BaselineMigration.folders(), &BaselineMigration.version/1)}
    end

    test "a Hasura database that applied exactly the baseline folders is adopted", context do
      state = Map.new(context.baseline, &{&1, false})

      assert Release.adoptable_versions(state, context.baseline) == {:ok, context.baseline}
    end

    test "refuses a database Hasura left dirty", context do
      [first | _] = context.baseline
      state = context.baseline |> Map.new(&{&1, false}) |> Map.put(first, true)

      assert {:error, message} = Release.adoptable_versions(state, context.baseline)
      assert message =~ "dirty"
      assert message =~ to_string(first)
    end

    test "refuses a database that has not applied every baseline folder", context do
      last = List.last(context.baseline)
      state = context.baseline |> List.delete(last) |> Map.new(&{&1, false})

      assert {:error, message} = Release.adoptable_versions(state, context.baseline)
      assert message =~ "missing"
      assert message =~ to_string(last)
    end

    test "refuses a database with a Hasura migration the baseline does not have", context do
      unknown = List.last(context.baseline) + 1
      state = context.baseline |> Map.new(&{&1, false}) |> Map.put(unknown, false)

      assert {:error, message} = Release.adoptable_versions(state, context.baseline)
      assert message =~ "not in the baseline"
      assert message =~ to_string(unknown)
    end
  end

  test "adoption refuses a database Hasura never migrated and changes nothing" do
    before = Ecto.Migrator.migrated_versions(ChurchAdmin.Repo)

    assert {:error, message} = Release.adopt_hasura_database()
    assert message =~ "hdb_catalog"
    assert Ecto.Migrator.migrated_versions(ChurchAdmin.Repo) == before
  end

  describe "a database Hasura migrated" do
    setup do
      baseline = Enum.map(BaselineMigration.folders(), &BaselineMigration.version/1)
      later = Ecto.Migrator.migrated_versions(ChurchAdmin.Repo) -- baseline
      cli_state = %{"migrations" => %{"default" => Map.new(baseline, &{to_string(&1), false})}}

      ChurchAdmin.Repo.query!("create schema hdb_catalog")
      ChurchAdmin.Repo.query!("create table hdb_catalog.hdb_version (cli_state jsonb not null)")
      ChurchAdmin.Repo.query!("insert into hdb_catalog.hdb_version values ($1)", [cli_state])
      ChurchAdmin.Repo.query!("delete from ash_schema_migrations")
      ChurchAdmin.Repo.query!("delete from public.shammas_levels")

      %{baseline: baseline, later: later}
    end

    defp recorded_versions do
      %{rows: rows} = ChurchAdmin.Repo.query!("select version from ash_schema_migrations")
      rows |> List.flatten() |> Enum.sort()
    end

    defp reference_rows do
      %{rows: [[count]]} = ChurchAdmin.Repo.query!("select count(*) from public.shammas_levels")
      count
    end

    test "is adopted: its Hasura versions are recorded, then later migrations run", context do
      assert Release.adopt_hasura_database(migrations: []) == :ok

      assert recorded_versions() == Enum.sort(context.baseline)
    end

    test "adoption never loads the reference seed into it" do
      assert Release.adopt_hasura_database(migrations: []) == :ok

      assert reference_rows() == 0
    end

    test "adopting it again changes nothing", context do
      assert Release.adopt_hasura_database(migrations: []) == :ok
      assert Release.adopt_hasura_database(migrations: []) == :ok

      assert recorded_versions() == Enum.sort(context.baseline)
    end

    test "migrate refuses it until it is adopted, pointing at adoption" do
      error = assert_raise RuntimeError, fn -> Release.migrate() end

      assert error.message =~ "adopt_hasura_database"
      assert recorded_versions() == []
    end

    test "migrate runs normally once it is adopted", context do
      ChurchAdmin.Repo.query!(
        "insert into ash_schema_migrations (version, inserted_at) select unnest($1::bigint[]), now()",
        [context.baseline ++ context.later]
      )

      assert Release.migrate() == :ok
      assert reference_rows() == 0
    end
  end

  describe "reference_seed_due?/2" do
    setup do
      baseline_versions = Enum.map(BaselineMigration.folders(), &BaselineMigration.version/1)

      %{baseline_versions: baseline_versions, after_baseline: List.last(baseline_versions) + 1}
    end

    test "a database without migrations needs it", context do
      assert Release.reference_seed_due?([], hasura_migrated?: false)

      assert context.baseline_versions
             |> Enum.take(3)
             |> Release.reference_seed_due?(hasura_migrated?: false)
    end

    test "so does one that stopped right after the baseline, before the seed was loaded",
         context do
      assert Release.reference_seed_due?(context.baseline_versions, hasura_migrated?: false)
    end

    test "a database that applied a migration after the baseline never gets it again",
         context do
      refute Release.reference_seed_due?(context.baseline_versions ++ [context.after_baseline],
               hasura_migrated?: false
             )
    end

    test "a database Hasura migrated never gets it, even when its adoption stopped " <>
           "before any later migration was recorded",
         context do
      refute Release.reference_seed_due?(context.baseline_versions, hasura_migrated?: true)
    end
  end
end
