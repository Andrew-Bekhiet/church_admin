import { nullIfHasuraFails } from "../../platform/hasura/null_if_hasura_fails";
import { Refusal } from "../../platform/pure/refusal";
import { isAccountClaimingByEmailEnabled } from "../data/account_claiming_switch";
import { findUserByEmail, getUidOfAuthId, tryLinkAuthAccount } from "../data/accounts";
import { setDefaultHasuraClaims } from "../data/firebase_accounts";

export async function claimUserByEmail({ uid: authId, email, customClaims }: {
  uid: string;
  email?: string;
  customClaims?: Record<string, unknown>;
}): Promise<void> {
  if (!(await isAccountClaimingByEmailEnabled())) {
    throw nothingToClaim("Account claiming by email is disabled", authId);
  }

  const uidOfAccount = customClaims?.["x-hasura-user-id"] ??
    await nullIfHasuraFails(getUidOfAuthId(authId));

  if (uidOfAccount) {
    console.error("Firebase account already has a Hasura user with uid", uidOfAccount);
    throw new Refusal("aborted", "Account already exists for this user");
  }

  if (!email) throw nothingToClaim("Firebase account has no email", authId);

  const claimedUid = await tryClaimUidOfEmail(email, authId);

  if (!claimedUid) throw nothingToClaim("No account to claim for Firebase user", authId);

  await setDefaultHasuraClaims(authId, claimedUid);
}

function nothingToClaim(reason: string, authId: string): Refusal {
  console.error(reason, authId);

  return new Refusal("not-found", "not-found");
}

async function tryClaimUidOfEmail(email: string, authId: string): Promise<string | null> {
  try {
    const user = await findUserByEmail(email);

    if (!user) {
      console.log("No user data found for email", email);

      return null;
    }

    if (user.authId && user.authId !== authId) {
      console.warn(
        "User data already linked to a different Firebase account",
        user.authId,
        "!=",
        authId,
      );

      return null;
    }

    if (await tryLinkAuthAccount({ uid: user.uid, authId })) return user.uid;

    console.error("Could not link auth account for user", authId);
  } catch (e) {
    console.error(e);
  }

  return null;
}
