import { getUidOfAuthId, releaseUserAccount } from "../data/accounts";
import { deleteFirebaseAccount } from "../data/firebase_accounts";

export async function deleteAccountAndKeepItsUser(authId: string): Promise<void> {
  const uid = await getUidOfAuthId(authId);

  if (uid) await releaseUserAccount(uid);

  await deleteFirebaseAccount(authId);
}
