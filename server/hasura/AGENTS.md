# Hasura metadata and Postgres migrations

## Migrations

- One directory per migration: `migrations/default/<timestamp>_<name>/{up,down}.sql`.
- **`<timestamp>` is the full Unix time in milliseconds when the migration was created**, as `hasura migrate create` writes it (e.g. `1762641860280`). Never a rounded or hand-picked number such as `1790400000000`: those collide across branches and misstate the order the migrations were written in.
- **Lowercase SQL keywords** and `if exists` / `if not exists` guards, matching recent siblings.
- Write a real `down.sql`. Prefer **failing loudly** over destroying data, and lock the table first so no row arrives between the check and the drop:

  ```sql
  lock table auth.users_data in access exclusive mode;

  do $$
  begin
    if exists (select 1 from auth.users_data where auth_id is null) then
      raise exception 'Cannot roll back: % pending invite(s) remain', (select count(*) from auth.users_data where auth_id is null);
    end if;
  end $$;
  ```

- **Production holds real users' data.** Migrations are additive and preserve existing rows; never treat the schema as greenfield or propose dropping what is there.
- SQL passes `sqlfluff` with the config in `server/hasura/.sqlfluff`. CI lints every changed migration (`check-sql-lint.yml`).
- Migrations deploy automatically on merge.

## Auth model

Permissions hang off `auth.users_data.uid` — never `auth_id`. `auth.users_permissions`, `auth.users_admin_on` and `persons.uid` are all keyed on it, and the JWT carries only `x-hasura-user-id = uid`. Anything that changes account identity must preserve that uid.

Before reusing a SQL permission function such as `auth.user_can_edit_user`, check it against the current Hasura metadata permissions for the tables involved. The two are maintained separately and can disagree.

`auth_id` is nullable so an admin can seed a pre-approved user — a `users_data` row plus its permission rows and a `persons` link — before the Firebase account exists. Sign-up and sign-in **claim** that row by attaching `auth_id` to it; they must never insert a second row for an address that already has one, or the seeded permissions are lost.

## Permission cache

Hasura's `_exists` permission checks read `auth.users_permissions_by_entity_id_cache`, a table that statement-level triggers on its input tables keep in step with the live view. Keep it a trigger-synced table:

- **A materialized view does not work.** Hasura evaluates an insert's permission check in the same statement as the insert, so a trigger that runs `refresh materialized view` fails with "cannot REFRESH … because it is being used by active queries in this session". Only a real Hasura mutation shows this; a scratch insert that does not read the view passes.
- **The sync runs in the writing transaction.** A nested client insert needs a later statement's check to see an earlier statement's rows, so an asynchronous refresh is out.
- **The sync waits on `pg_advisory_xact_lock` in a statement of its own.** Without it, two transactions that only grant something together leave the cache missing a row.
- **A migration that rebuilds the cache runs `lock table … in share mode` on every input table first**, or a write that commits between the build's snapshot and the trigger's creation never reaches the cache.

## Schema the client sees

`client/lib/src/core/graphql/schema.graphql` is the `user`-role schema Hasura serves. After changing migrations or metadata, refresh it and regenerate the client with the `graphql-codegen` skill (`.claude/skills/graphql-codegen/SKILL.md`); CI fails when it drifts.
