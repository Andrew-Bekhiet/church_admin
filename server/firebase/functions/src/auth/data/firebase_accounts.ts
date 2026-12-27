import { getAuth } from "firebase-admin/auth";
import { defaultHasuraClaims } from "../domain/default_hasura_claims";

export async function isAnyFirebaseAccountStored(): Promise<boolean> {
  const { users } = await getAuth().listUsers(1);

  return users.length > 0;
}

export async function markEmailVerified(authId: string): Promise<void> {
  await getAuth().updateUser(authId, { emailVerified: true });
}

export async function setDefaultHasuraClaims(authId: string, uid: string): Promise<void> {
  await getAuth().setCustomUserClaims(authId, defaultHasuraClaims(uid));
}

export async function deleteFirebaseAccount(authId: string): Promise<void> {
  await getAuth().deleteUser(authId);
}
