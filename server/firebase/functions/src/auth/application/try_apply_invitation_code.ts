import { tryClaimInvitation } from "../data/accounts";
import { markEmailVerified, setDefaultHasuraClaims } from "../data/firebase_accounts";

export async function tryApplyInvitationCode(
  code: string,
  { uid: authId, email, emailVerified }: { uid: string; email?: string; emailVerified: boolean },
): Promise<boolean> {
  if (!email) {
    console.error("Firebase account has no email", authId);

    return false;
  }

  const claimedUser = await tryClaimInvitation({ code, authId, email }).catch((e: unknown) => {
    console.error("Could not claim invitation", authId, e);

    return null;
  });

  if (!claimedUser?.uid) {
    console.error("Invitation code could not be claimed", authId);

    return false;
  }

  if (!emailVerified) await markEmailVerified(authId);
  await setDefaultHasuraClaims(authId, claimedUser.uid);

  return true;
}
