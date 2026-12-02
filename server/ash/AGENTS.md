# Agent guide — server/ash

The church_admin backend: Phoenix 1.8 (API only) + Ash 3, OTP app `:church_admin`, modules `ChurchAdmin` / `ChurchAdminWeb`. Names and comments follow the root [`AGENTS.md`](../../AGENTS.md) (a name tells the whole truth; aim for zero comments).

## How to work here

- **Ash first.** Model behaviour as resources, actions, changes, validations, calculations and policies. Reach for plain Ecto or raw SQL only when Ash has no feature for it.
- **Generators first.** Create and change code with `mix ash.gen.*`, `mix igniter.install` and `mix ash.codegen <name>` (which writes the Ecto migration and resource snapshot) before writing boilerplate by hand. Review every generated migration.
- **Tests first.** Write the ExUnit test against the real schema, watch it fail, then make it pass.
- **Schema.** `priv/repo/baseline/<hasura version>_<name>/up.sql` is the frozen Hasura-era schema; each folder is applied by its own Ecto migration in `priv/repo/migrations/` with the folder's version. Never edit an existing folder. Hasura-era migrations that master adds meanwhile are appended as new folders (with a stub in `priv/repo/migrations/baseline/`) and are not rewritten as Ecto migrations. Every other schema change is a new Ecto migration.
- **Ids are UUIDv7.** A uuid primary key the app generates defaults to `&Ash.UUIDv7.generate/0` (`UuidV7PrimaryKeysTest` fails otherwise); the columns stay `uuid`, so existing v4 rows keep working. The database defaults (`gen_random_uuid()`) move to Postgres 18's native `uuidv7()` when the server is upgraded; until then each resource pins its key with `migration_defaults <key>: ~S[fragment("gen_random_uuid()")]`, or `mix ash.codegen --check` reports a `uuid_generate_v7()` default.
- Before using an Ash package feature, read its skill in `.claude/skills/` or its usage rules below.

## Local database

`dev/db.sh up|down|reset|psql|psql-test` runs Postgres (built from `server/postgres`) under the compose project `church-admin-ash-dev`: dev on `localhost:55432`, test on `localhost:55433`, both with database `church_admin`. `reset` recreates both: dev is built and seeded with `mix church_admin.setup`, test is only migrated with `MIX_ENV=test mix ecto.migrate`. `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME` (and `TEST_DB_PORT`, `TEST_DB_NAME` for tests) override the defaults. The baseline replays into a database of any name (`ChurchAdmin.Repo.BaselineDatabaseName` adapts the statements that name it), so dev and test may share one server under different names; pg_cron is created only in the database `cron.database_name` names, which the compose files set from `DB_NAME`. A second checkout sets `ASH_DB_PROJECT`, `DB_PORT` and `TEST_DB_PORT` (e.g. `church-admin-ash-lane2`, 55442, 55443) to get its own servers.

**Never touch the `church-admin-local` compose project or its volumes** — it holds the user's own stack.

`mix church_admin.setup [--services | --scale small|medium]` migrates to the last baseline version, loads the reference seed (`priv/repo/seeds/`), with `--services` also the services seed, with `--scale` the services seed and the generated file, then migrates the rest (a database that already applied the last baseline version is only migrated, never reseeded); `dev/db.sh reset` runs it with `small` for dev only (`SEED_SCALE=medium` for more); the test database is built with `MIX_ENV=test mix ecto.migrate` and holds no seed data, so tests create the rows they need through `Factory`. `mix church_admin.seed.gen --scale small|medium` writes `priv/repo/seeds/generated/<scale>.sql` and `<scale>.auth_emulator.json` (deterministic; `small` is committed, `medium` is git-ignored and rebuilt on demand). The SQL targets the baseline schema, so the generator and its tests live in `dev/lib/` (compiled in dev and test only). Every seeded account signs in with the password in `ChurchAdmin.Dev.SeedGenerator.AuthEmulator.dev_password/0`; import `<scale>.auth_emulator.json` into the Auth emulator by POSTing it to `/identitytoolkit.googleapis.com/v1/projects/<project>/accounts:batchCreate`.

`dev/compare_baseline_schema.sh` proves the Ecto baseline produces the same schema as master's Hasura migrations.

## Adopting a Hasura-era database

`ChurchAdmin.Release.adopt_hasura_database()` (a release runs it with `bin/church_admin eval`; a checkout with `mix church_admin.adopt_hasura_database`) hands a database master's Hasura migrated over to Ash: it refuses, changing nothing, unless `hdb_catalog.hdb_version.cli_state` lists exactly the baseline folders with none dirty, then records those versions in `ash_schema_migrations` and applies every later migration. It never loads the reference seed (production already holds those rows, and its own rows win). Running it again only migrates. `ChurchAdmin.Release.migrate()`, which the production image runs on every start, raises on a Hasura-migrated database with no baseline version recorded, so a container pointed at an unadopted database fails to start instead of replaying the baseline onto it.

## Parity harness

`dev/parity/` proves the Ash backend against master's Hasura (doc 8, verification rules 1–6 and 8) on **shadow twins**: two local databases restored from one snapshot, twin A served by master's Hasura (`MASTER_REF`, default a46870a66), twin B adopted and migrated by Ash. Every rule writes a CSV and is judged by `dev/parity/expected_differences.exs` (rule 5): each entry names a rule, optional `subject`/`kind`/`key`/`user` patterns (`*` globs, lists), a reason and a Linear issue; a run fails on an unexplained difference and, when it covered every user and case, on an entry that explains nothing. Entries take only those keys and need at least one matcher; an entry is stale when it, or any single item of one of its pattern lists, explains nothing. Exit codes: 0 explained, 1 differences or stale entries, 2 the harness failed (a rule that crashes before writing its report counts as 2), 64 refused before running (an OUT_DIR that is not a directory, a `--command` or `--uid` that matches nothing, a Docker endpoint that is not a local `unix://` socket). The scripts run under `umask 077` and make OUT_DIR 0700, since reports quote real rows. `user` reads `<approved|unapproved>/<user type>:<uid>`, so entries can name a kind of actor on any snapshot. Docker steps run outside the sandbox. Compose projects start with `church-admin-ash-parity` (`PARITY_PROJECT`); ports twin A 55522, Hasura 55590, twin B 55523, snapshot builder 55524 (`PARITY_*_PORT`). The pure parts live in `dev/lib/church_admin/dev/parity/` with tests.

```sh
dev/parity/snapshot.sh OUT/seed.dump            # dev snapshot: master's migrations + seeds + small fixture
dev/parity/twins.sh up OUT/seed.dump OUT        # restore into both twins, rule-1 manifest, adopt twin B
dev/parity/check.sh preservation OUT            # rule 1: row counts, per-column and whole-row checksums kept
dev/parity/check.sh read OUT [--uid U] [--root R]   # rule 2: keys, flags, every shared field, counts
dev/parity/export_query_cases.sh OUT            # rule 3 input: each client's translation of every case
dev/parity/check.sh query OUT [--case TEXT]     # rule 3: ordered ids page by page (>= 3 pages)
dev/parity/check.sh write OUT [--command C] [--uid U]   # rule 4: probed commands x actor pattern x scope
dev/parity/check.sh timings OUT                 # rule 8 groundwork: first-page timings, both twins
dev/parity/check.sh all OUT                     # rules 1-4
dev/parity/self_test.sh OUT                     # rule 6: patched scratch copies must fail rules 2 and 4, unpatched ones must not
dev/parity/twins.sh down
```

- The dev snapshot keeps only the fixture's own edit history: the edits master's triggers stamp with the load time would leave most records with tied latest edits, which `history.latest_edits` breaks per query plan.
- Rule 2 (`read_parity.exs`, roots in `dev/equivalence_roots.exs`) compares, per plain root, every scalar field Hasura's role `user` can select that matches a public Ash attribute, calculation or aggregate by column name; a field only one side exposes is a difference. An extra Ash row of the actor's own person (by `persons.uid`: the person itself, a row with its `person_id`, or a history row of its record) is `extra_in_ash_own_person`, so an entry for decision 110 explains no other person's rows. `via`, `nested` and `through` roots compare keys only, and Ash's sortable values of related rows (`*_name`, `last_*`) are not value-compared yet.
- Rule 3 runs one exporter (`query_cases/`) in `git archive` copies of master's and this commit's client, so each side uses its own filter and sort translation; and/or/not combinations are built from the value-free filters both clients offer. Master's cases through a many-to-many's join rows (`adminUsers.user`, `tags.tag`) are paired with this client's cases on the list itself, and master's matrix copy gets the gender sample value it lacks. Sample values come from the Patrol matrix, so many filtered cases are vacuous (fewer than three rows): they are counted apart, never as passes, and more than 40% of them fails the rule. Pages never exceed the resource's max page size; a case Hasura rejects still runs on Ash. A case a client offers but fails to translate is a `case_untranslatable_in_master`, `_in_branch` or `_in_both` difference. A compared plain case's `key` is its type followed by facts about master's filter, read from Hasura's schema (`ChurchAdmin.Dev.Parity.HasuraFilterShape`: an empty comparison on a column, a negation inside a to-many or to-one relationship, a date-only bound on a timestamp; and, for a multi-select is-empty case whose filter equals its is-not-empty twin's, whether the branch's own two results partition the list), so entries match the cause of a difference class rather than case names; a combination differing only through components that entries explain is explained by them (`Gate.verdict/3` `components:`).
- Rule 4 (`write_parity.exs`, commands in `write_commands.exs`) clones `church_admin_probe` (the snapshot plus capture-only `AFTER` row triggers) into `church_admin` on both twins for every probe, runs master's client mutation (from `MASTER_REF`'s `.gql` files with their fragments) as role `user` on twin A and this checkout's client mutation (its `.graphql` file with its fragments) on twin B, in-process through the `/gql` phases as the actor `ActorLoader` builds for the uid (`ChurchAdmin.Dev.Parity.BranchCommand`), so AshGraphql finds the target with the actor's read policies as the API does; and compares net row changes with generated keys and probe-time timestamps normalised. Each actor gets an `in_scope` and an `out_of_scope` target per command; an out-of-scope target that is already soft-deleted is labelled `out_of_scope_soft_deleted`, so entries can tell writes to archived rows from writes outside the actor's scope. Actors: one per distinct permission and grant shape; a command naming a `grant` (`deleteData` for the deletes, `changeDataChecks` for the data-check overrides) also probes every actor that can edit with that permission inserted on both twins after the reset, labelled `<actor> +<permission>` (`ChurchAdmin.Dev.Parity.ProbeGrants`). Hasura's null answer counts as accepted when the probe wrote rows on twin A (master's soft-delete triggers cancel a by-pk delete after setting `deleted_at`). Ash's answer is read from the first error code: `forbidden`, `not_found` (a target the actor cannot read) and the domain codes count as rejections, while `something_went_wrong` or a raise while the document runs is `crashed`, an outcome no Hasura answer matches (the API answers 500, possibly after writing), reported as its own `ash_crashed` difference so that no entry written for a rejection explains it. A Hasura validation error, a branch document the schema refuses or a probe that fails to build exits 2, a command no actor got accepted with an effect on both twins is a `vacuous_command` difference, and `write-outcomes.csv` lists every probe. Not probed yet: Cloud Functions commands (user creation, invitations, account claim, account deletion, export, push registration, fingerprint ingest), creates other than `insertPerson` and `createTag`, updates that move a row out of the actor's scope, `updateMeeting`, `updateUser`, `updateUserPermissions`, photos and preferences.
- The maintainer's real-data run is `dev/parity/shadow_run_wizard.sh`: it takes the path of a dump the maintainer made and never connects to production. `twins.sh up` writes the twins' identity (the snapshot's SHA-256, `MASTER_REF` and this checkout's commit; `twins.sh identity DUMP` prints the same) to `OUT_DIR/twins-identity` and into both twins, and the wizard reuses running twins only when `twins.sh verify DUMP OUT_DIR` finds that identity in all three; it exits 1 unless every rule it ran was explained.

## Local stack

`server/docker-compose.yml` is the whole backend: `postgres` (built from `server/postgres`, volume `pgdata_ash`), `ash` (built from `server/ash/Dockerfile`, running in dev env on `localhost:8080`, `/healthz`, `/gql`, `/socket`) and `firebase-emulators` (Auth 9099, Storage 9199, Database 9000, UI 4000; no functions emulator). There is no Hasura and no Cloud Functions. `/socket` serves server-side live queries on the `live_queries` topic (`LiveQueriesChannel`: `live:register`, `live:unregister`, `live:resync`, answered by `live:result` pushes); `ReplicationStream` feeds `Broadcaster`, which drives `Live.Registry`, and Postgres needs `wal_level = logical`, which `server/postgres` sets. The client's `API_SERVER_URL` is `http://localhost:8080`.

```sh
cp server/example.env server/.env   # set POSTGRES_PASSWORD
docker compose -f server/docker-compose.yml --env-file server/.env up -d --build --wait
```

The compose file sets `PUBLIC_URL` to `http://localhost:$ASH_PORT`, the origin clients reach the published port on; dev-env runtime config turns it into the endpoint's `url`, so export links point at it instead of the container's own port 4100. Prod ignores it and builds links from `PHX_HOST`. Photo and APK links point at the Storage emulator itself: dev uses the `FirebaseEmulator` storage adapter, which rewrites them to `FIREBASE_STORAGE_EMULATOR_PUBLIC_URL` (`http://localhost:9199`) instead of the in-compose `firebase-emulators:9199`.

The `ash` container runs `mix church_admin.setup $ASH_SETUP_ARGS` and then `mix phx.server`. `setup` migrates and seeds only a database that has not applied the last baseline version yet, so restarts keep the data: `ASH_SETUP_ARGS=--services` (the default) loads the reference data and the sample services, `--scale small|medium` also the generated people (import `<scale>.auth_emulator.json` into the Auth emulator for their sign-ins). Change it only on a fresh volume (`docker compose down -v`).

The first administrator is the email named to `ChurchAdmin.Release.bootstrap_admin/1`; there is no first-sign-up rule. Sign up in the app (or the Auth emulator), then `docker compose -f server/docker-compose.yml --env-file server/.env exec ash mix church_admin.bootstrap_admin --email you@example.com`. Before sign-up it only helps while `ACCOUNT_CLAIMING_BY_EMAIL` is true (the compose and dev default; prod and `docker-compose.e2e.yml` default it to false): the later sign-up then claims the seeded row.

Production image (2026-11-04): the same `server/ash/Dockerfile` builds a Mix release when the build arg `MIX_ENV=prod` is set (`docker build --build-arg MIX_ENV=prod server/ash`; on Railway, the service variable `MIX_ENV=prod`); the default `dev` is the compose image above. Its start command runs `ChurchAdmin.Release.migrate()` (baseline, the reference seed while no migration after the baseline is recorded and Hasura never migrated the database, so an adopted database never gets it, even when its adoption stopped before a later migration; then the remaining migrations; safe on every restart, never the dev seed) and then the server on `$PORT`, bound to `::` unless `HTTP_BIND_IP` says otherwise. It needs `DATABASE_URL`, `SECRET_KEY_BASE`, `PHX_HOST` and `FIREBASE_PROJECT_ID`; `config/runtime.exs` holds the optional ones (`ECTO_IPV6`, `POOL_SIZE`, `GOOGLE_APPLICATION_CREDENTIALS_JSON`, `GCS_SIGNING_SERVICE_ACCOUNT`, the bucket names, `CORS_ALLOWED_ORIGINS`, `FINGERPRINT_SYNC_SECRET`, without which `POST /api/fingerprint/punches` answers 401 to the BioTime poller). Without the Google credentials the server boots and every photo, FCM and Identity Toolkit call fails with a `:credentials` error.

The default project name is `church-admin-local`, the user's own stack; agents always pass `-p church-admin-ash-<lane>`. A stack from before the Ash backend keeps its Hasura-migrated volume `church-admin-local_pgdata`; the new stack starts a fresh `pgdata_ash`.

`server/scripts/e2e-backend.sh up|down|logs|compose` is the hermetic variant for the Patrol journeys (compose project `church-admin-e2e`, override with `E2E_COMPOSE_PROJECT`, Firebase project `demo-church-admin`): fresh database, admin `admin@e2e.test` signed up through the Auth emulator and bootstrapped, then checked through `/gql` with the admin's ID token. `client/patrol_test/support/e2e_backend.dart` talks to the same `/gql` as that admin.

## Write building blocks

Reuse these in write actions instead of re-deriving them; each moduledoc shows its options.

- `ChurchAdmin.History.Changes.RecordEdit`: writes the `history.edit_history` rows for creates, updates and soft deletes (`change {RecordEdit, table: "persons"}, on: [:create, :update, :destroy]`).
- `ChurchAdmin.Changes.StampActor`: sets an audit column such as `recorded_by` from the actor's uid (`change {StampActor, attribute: :recorded_by}, on: :create`).
- `ChurchAdmin.Validations.InvariantHolds`: checks an invariant against the written state inside the transaction and fails with a domain code (`change {InvariantHolds, code: Codes.validation_invalid(), violations: &M.f/1}`).
- `ChurchAdmin.Errors.Codes`: the client-facing error codes as functions (`Codes.user_email_taken()`); raise them through `ChurchAdmin.Errors.DomainError`.
- AshGraphql 1.x reports a generic action's error twice with `root_level_errors? true` (its resolver both puts the error on the resolution and appends it again in `add_root_errors`, the second copy with a `["input", field]` path); it is upstream behaviour with no setting or handler hook to avoid it, and clients read the first entry.
- `ChurchAdmin.Changes.AfterActionFailure.roll_back/2`: fail the `after_action` hook of any change that implements `atomic/3` with it, because Ash 3.36.1 commits a single atomic update whose hook returned an error. `AtomicAfterActionGuardTest` fails for a change in `lib/` that forgets it.
- `ChurchAdmin.Notifications.PermissionHolderAlert`: what FCM alert workers share, `targets_of_holders/1` (registration tokens and Firebase installation IDs) and `deliver_each/3` (which deletes the targets FCM reports not registered and returns the other failures); the worker decides whether a failure retries (`StudyYearRollAlert` fails the job, `ScreenCaptureAlert` logs it, since a retry would re-send to everyone who already got it).
- `ChurchAdmin.Files.Storage`: object storage behind one behaviour; callers never name an adapter (`config :church_admin, ChurchAdmin.Files.Storage, adapter: ...`: `GoogleCloudStorage` in prod, `FirebaseEmulator` in dev and test). Files kept in storage reach clients through `upload_link/3` and `download_link/3`, short-lived links straight to storage issued after the action's own access check; prod signs them as V4 signed URLs (`GCS_URL_SIGNER`, `GCS_SIGNING_SERVICE_ACCOUNT`). A photo upload lands in a staging object `uploads/<table>/<id>/<uuid>` and becomes the photo only through `confirmPhotoUpload`, which deletes it; a bucket lifecycle rule that deletes `uploads/` after a day (not set up yet) catches the unconfirmed ones.
- `ChurchAdminWeb.FileToken` and `ChurchAdminWeb.FileController`: short-lived `/api/files/:token` URLs for files Ash builds itself, such as exports. A generic action issues `FileToken.issue(op, uid, params)` and returns `FileToken.download_url/2`; a new operation adds its window to `FileToken`'s `@max_age_seconds` and a `serve/2` clause to the controller, which re-checks the user's rights when the file is fetched (`ChurchAdmin.Exports.IssueDownloadLink` and the `:export` clause are the example).

## Verification

Run `mix precommit` (retired-dependency audit, compile with warnings as errors, unused-lock check, format, credo, tests) and keep it clean before reporting work done.

<!-- usage-rules-start -->
<!-- usage_rules-start -->
## usage_rules usage
_A config-driven dev tool for Elixir projects to manage AGENTS.md files and agent skills from dependencies_

## Using Usage Rules

Many packages have usage rules, which you should *thoroughly* consult before taking any
action. These usage rules contain guidelines and rules *directly from the package authors*.
They are your best source of knowledge for making decisions.

## Modules & functions in the current app and dependencies

When looking for docs for modules & functions that are dependencies of the current project,
or for Elixir itself, use `mix usage_rules.docs`

```
# Search a whole module
mix usage_rules.docs Enum

# Search a specific function
mix usage_rules.docs Enum.zip

# Search a specific function & arity
mix usage_rules.docs Enum.zip/1
```


## Searching Documentation

You should also consult the documentation of any tools you are using, early and often. The best 
way to accomplish this is to use the `usage_rules.search_docs` mix task. Once you have
found what you are looking for, use the links in the search results to get more detail. For example:

```
# Search docs for all packages in the current application, including Elixir
mix usage_rules.search_docs Enum.zip

# Search docs for specific packages
mix usage_rules.search_docs Req.get -p req

# Search docs for multi-word queries
mix usage_rules.search_docs "making requests" -p req

# Search only in titles (useful for finding specific functions/modules)
mix usage_rules.search_docs "Enum.zip" --query-by title
```


<!-- usage_rules-end -->
<!-- usage_rules:elixir-start -->
## usage_rules:elixir usage
# Elixir Core Usage Rules

## Pattern Matching
- Use pattern matching over conditional logic when possible
- Prefer to match on function heads instead of using `if`/`else` or `case` in function bodies
- `%{}` matches ANY map, not just empty maps. Use `map_size(map) == 0` guard to check for truly empty maps

## Error Handling
- Use `{:ok, result}` and `{:error, reason}` tuples for operations that can fail
- Avoid raising exceptions for control flow
- Use `with` for chaining operations that return `{:ok, _}` or `{:error, _}`

## Common Mistakes to Avoid
- Elixir has no `return` statement, nor early returns. The last expression in a block is always returned.
- Don't use `Enum` functions on large collections when `Stream` is more appropriate
- Avoid nested `case` statements - refactor to a single `case`, `with` or separate functions
- Don't use `String.to_atom/1` on user input (memory leak risk)
- Lists and enumerables cannot be indexed with brackets. Use pattern matching or `Enum` functions
- Prefer `Enum` functions like `Enum.reduce` over recursion
- When recursion is necessary, prefer to use pattern matching in function heads for base case detection
- Using the process dictionary is typically a sign of unidiomatic code
- Only use macros if explicitly requested
- There are many useful standard library functions, prefer to use them where possible

## Function Design
- Use guard clauses: `when is_binary(name) and byte_size(name) > 0`
- Prefer multiple function clauses over complex conditional logic
- Name functions descriptively: `calculate_total_price/2` not `calc/2`
- Predicate function names should not start with `is` and should end in a question mark.
- Names like `is_thing` should be reserved for guards

## Data Structures
- Use structs over maps when the shape is known: `defstruct [:name, :age]`
- Prefer keyword lists for options: `[timeout: 5000, retries: 3]`
- Use maps for dynamic key-value data
- Prefer to prepend to lists `[new | list]` not `list ++ [new]`

## Mix Tasks

- Use `mix help` to list available mix tasks
- Use `mix help task_name` to get docs for an individual task
- Read the docs and options fully before using tasks

## Testing
- Run tests in a specific file with `mix test test/my_test.exs` and a specific test with the line number `mix test path/to/test.exs:123`
- Limit the number of failed tests with `mix test --max-failures n`
- Use `@tag` to tag specific tests, and `mix test --only tag` to run only those tests
- Use `assert_raise` for testing expected exceptions: `assert_raise ArgumentError, fn -> invalid_function() end`
- Use `mix help test` to for full documentation on running tests

## Debugging

- Use `dbg/1` to print values while debugging. This will display the formatted value and other relevant information in the console.

<!-- usage_rules:elixir-end -->
<!-- usage_rules:otp-start -->
## usage_rules:otp usage
# OTP Usage Rules

## GenServer Best Practices
- Keep state simple and serializable
- Handle all expected messages explicitly
- Use `handle_continue/2` for post-init work
- Implement proper cleanup in `terminate/2` when necessary

## Process Communication
- Use `GenServer.call/3` for synchronous requests expecting replies
- Use `GenServer.cast/2` for fire-and-forget messages.
- When in doubt, use `call` over `cast`, to ensure back-pressure
- Set appropriate timeouts for `call/3` operations

## Fault Tolerance
- Set up processes such that they can handle crashing and being restarted by supervisors
- Use `:max_restarts` and `:max_seconds` to prevent restart loops

## Task and Async
- Use `Task.Supervisor` for better fault tolerance
- Handle task failures with `Task.yield/2` or `Task.shutdown/2`
- Set appropriate task timeouts
- Use `Task.async_stream/3` for concurrent enumeration with back-pressure

<!-- usage_rules:otp-end -->
<!-- ash-start -->
## ash usage
_A declarative, extensible framework for building Elixir applications._

# Rules for working with Ash

## Understanding Ash

Ash is an opinionated, composable framework for building applications in Elixir. It provides a declarative approach to modeling your domain with resources at the center. Read documentation  *before* attempting to use its features. Do not assume that you have prior knowledge of the framework or its conventions.


<!-- ash-end -->
<!-- ash_graphql-start -->
## ash_graphql usage
_The extension for building GraphQL APIs with Ash_

# Rules for working with AshGraphql

## Understanding AshGraphql

AshGraphql is a package for integrating Ash Framework with GraphQL. It provides tools for generating GraphQL types, queries, mutations, and subscriptions from your Ash resources. AshGraphql leverages Absinthe under the hood to create a seamless integration between your Ash resources and GraphQL API.

<!-- ash_graphql-end -->
<!-- ash_oban-start -->
## ash_oban usage
_The extension for integrating Ash resources with Oban._

# Rules for working with AshOban

## Understanding AshOban

AshOban is a package that integrates the Ash Framework with Oban, a robust job processing system for Elixir. It enables you to define triggers that can execute background jobs based on specific conditions in your Ash resources, as well as schedule periodic actions. AshOban is particularly useful for handling asynchronous tasks, background processing, and scheduled operations in your Ash application.

<!-- ash_oban-end -->
<!-- ash_postgres-start -->
## ash_postgres usage
_The PostgreSQL data layer for Ash Framework_

# Rules for working with AshPostgres

## Understanding AshPostgres

AshPostgres is the PostgreSQL data layer for Ash Framework. It's the most fully-featured Ash data layer and should be your default choice unless you have specific requirements for another data layer. Any PostgreSQL version higher than 13 is fully supported.

Remember that using AshPostgres provides a full-featured PostgreSQL data layer for your Ash application, giving you both the structure and declarative approach of Ash along with the power and flexibility of PostgreSQL.

<!-- ash_postgres-end -->
<!-- igniter-start -->
## igniter usage
_A code generation and project patching framework_

# Rules for working with Igniter

## Understanding Igniter

Igniter is a code generation and project patching framework that enables semantic manipulation of Elixir codebases. It provides tools for creating intelligent generators that can both create new files and modify existing ones safely. Igniter works with AST (Abstract Syntax Trees) through Sourceror.Zipper to make precise, context-aware changes to your code.

## Available Modules

### Project-Level Modules (`Igniter.Project.*`)

- **`Igniter.Project.Application`** - Working with Application modules and application configuration
- **`Igniter.Project.Config`** - Modifying Elixir config files (config.exs, runtime.exs, etc.)
- **`Igniter.Project.Deps`** - Managing dependencies declared in mix.exs
- **`Igniter.Project.Formatter`** - Interacting with .formatter.exs files
- **`Igniter.Project.IgniterConfig`** - Managing .igniter.exs configuration files
- **`Igniter.Project.MixProject`** - Updating project configuration in mix.exs
- **`Igniter.Project.Module`** - Creating and managing modules with proper file placement
- **`Igniter.Project.TaskAliases`** - Managing task aliases in mix.exs
- **`Igniter.Project.Test`** - Working with test and test support files

### Code-Level Modules (`Igniter.Code.*`)

- **`Igniter.Code.Common`** - General purpose utilities for working with Sourceror.Zipper
- **`Igniter.Code.Function`** - Working with function definitions and calls
- **`Igniter.Code.Keyword`** - Manipulating keyword lists
- **`Igniter.Code.List`** - Working with lists in AST
- **`Igniter.Code.Map`** - Manipulating maps
- **`Igniter.Code.Module`** - Working with module definitions and usage
- **`Igniter.Code.String`** - Utilities for string literals
- **`Igniter.Code.Tuple`** - Working with tuples

<!-- igniter-end -->
<!-- phoenix:phoenix-start -->
## phoenix:phoenix usage
## Phoenix guidelines

- Remember Phoenix router `scope` blocks include an optional alias which is prefixed for all routes within the scope. **Always** be mindful of this when creating routes within a scope to avoid duplicate module prefixes.

- You **never** need to create your own `alias` for route definitions! The `scope` provides the alias, ie:

      scope "/admin", AppWeb.Admin do
        pipe_through :browser

        live "/users", UserLive, :index
      end

  the UserLive route would point to the `AppWeb.Admin.UserLive` module

- `Phoenix.View` no longer is needed or included with Phoenix, don't use it

<!-- phoenix:phoenix-end -->
<!-- phoenix:ecto-start -->
## phoenix:ecto usage
## Ecto Guidelines

- **Always** preload Ecto associations in queries when they'll be accessed in templates, ie a message that needs to reference the `message.user.email`
- Remember `import Ecto.Query` and other supporting modules when you write `seeds.exs`
- `Ecto.Schema` fields always use the `:string` type, even for `:text`, columns, ie: `field :name, :string`
- `Ecto.Changeset.validate_number/2` **DOES NOT SUPPORT the `:allow_nil` option**. By default, Ecto validations only run if a change for the given field exists and the change value is not nil, so such as option is never needed
- You **must** use `Ecto.Changeset.get_field(changeset, :field)` to access changeset fields
- Fields which are set programmatically, such as `user_id`, must not be listed in `cast` calls or similar for security purposes. Instead they must be explicitly set when creating the struct
- **Always** invoke `mix ecto.gen.migration migration_name_using_underscores` when generating migration files, so the correct timestamp and conventions are applied

<!-- phoenix:ecto-end -->
<!-- usage-rules-end -->
