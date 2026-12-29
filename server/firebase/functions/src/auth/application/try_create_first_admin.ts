import { nullIfHasuraFails } from "../../platform/hasura/null_if_hasura_fails";
import { createAdminUser, createServantPersonOfUser, getAllAvailablePermissions } from "../data/created_users";

export async function tryCreateFirstAdmin(
  { authId, email, displayName }: { authId: string; email: string; displayName?: string },
): Promise<{ uid: string } | null> {
  const permissions = await nullIfHasuraFails(getAllAvailablePermissions()) ?? [];
  const admin = await nullIfHasuraFails(createAdminUser({ authId, email, permissions }));

  if (!admin) return null;

  await nullIfHasuraFails(createServantPersonOfUser({
    name: displayName ?? email ?? "Admin",
    uid: admin.uid,
  }));

  return admin;
}
