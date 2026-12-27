import { randomUUID } from "node:crypto";
import { Caller } from "./callables";
import { runSql, sqlText } from "./local_hasura";

export interface StoredUser {
  authId: string | null;
  name: string;
  email: string | null;
  permissions: string[];
  personName: string | null;
}

export async function seedCallerHolding(...permissions: string[]): Promise<Required<Pick<Caller, "authId" | "uid">>> {
  const uid = await seedUser({ authId: `auth-${randomUUID()}`, permissions });
  const { authId } = await storedUserOf(uid) as StoredUser;

  return { uid, authId: authId! };
}

export async function seedUser({
  authId = null,
  email,
  permissions = [],
}: { authId?: string | null; email?: string; permissions?: string[] } = {}): Promise<string> {
  const uid = randomUUID();
  const permissionRows = permissions.map((permission) => `('${uid}', ${sqlText(permission)})`);

  await runSql(
    `insert into auth.users_data (uid, name, email, auth_id)
     values ('${uid}', 'user ${uid}', ${sqlText(email ?? `${uid}@test.local`)},
       ${authId === null ? "null" : sqlText(authId)});
     ${permissionRows.length > 0
    ? `insert into auth.users_permissions (uid, permission) values ${permissionRows.join(", ")};`
    : ""}`,
  );

  return uid;
}

export async function storedUserOf(uid: string): Promise<StoredUser | undefined> {
  const [row] = await runSql(
    `select json_build_object(
       'authId', u.auth_id,
       'name', u.name,
       'email', u.email,
       'permissions', (select coalesce(json_agg(p.permission order by p.permission), '[]')
                       from auth.users_permissions as p where p.uid = u.uid),
       'personName', (select name from public.persons where uid = u.uid)
     )::text from auth.users_data as u where u.uid = '${uid}';`,
  );

  return row && JSON.parse(row[0]);
}

export async function uidOfAuthId(authId: string): Promise<string | undefined> {
  const rows = await runSql(`select uid::text from auth.users_data where auth_id = ${sqlText(authId)};`);

  return rows[0]?.[0];
}

export async function seedInvitationOf(uid: string): Promise<string> {
  const createdBy = await seedUser();
  const [[code]] = await runSql(
    `insert into auth.invitations (user_uid, created_by) values ('${uid}', '${createdBy}') returning code;`,
  );

  return code;
}
