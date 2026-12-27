import { HttpsError } from "firebase-functions/v2/https";
import { beforeUserCreated } from "firebase-functions/v2/identity";
import { tryCreateFirstAdmin } from "./application/try_create_first_admin";
import { isAnyFirebaseAccountStored } from "./data/firebase_accounts";
import { defaultHasuraClaims } from "./domain/default_hasura_claims";

export const beforeUserSignUp = beforeUserCreated(async (event) => {
  if (await isAnyFirebaseAccountStored()) return;

  const { uid: authId, email, displayName } = event.data!;
  const admin = await tryCreateFirstAdmin({ authId, email: email!, displayName });

  if (!admin) {
    console.error("Could not insert user into database");
    throw new HttpsError("unknown", "");
  }

  return { emailVerified: true, customClaims: defaultHasuraClaims(admin.uid) };
});
