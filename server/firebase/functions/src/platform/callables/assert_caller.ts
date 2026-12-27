import { getAuth, UserRecord } from "firebase-admin/auth";
import { https } from "firebase-functions/v2";
import { AuthData } from "firebase-functions/v2/tasks";
import { nullIfHasuraFails } from "../hasura/null_if_hasura_fails";
import { getCallerApproval } from "./get_caller_approval";

export interface ApprovedCaller {
  authUser: UserRecord;
  uidLinkedToAuthId: string | null;
}

function assertAuthenticated(authData: AuthData | undefined): AuthData {
  if (!authData) {
    console.error("User not authenticated");
    throw new https.HttpsError("unauthenticated", "unauthenticated");
  }

  return authData;
}

export async function assertUserAuthenticated(
  authData: AuthData | undefined,
): Promise<UserRecord> {
  return getAuth().getUser(assertAuthenticated(authData).uid);
}

export async function assertUserEmailVerified(
  authData: AuthData | undefined,
): Promise<UserRecord> {
  const authUser = await assertUserAuthenticated(authData);

  if (!authUser.emailVerified) {
    console.error("User email not verified", authUser.uid);
    throw new https.HttpsError("unauthenticated", "unauthenticated");
  }

  return authUser;
}

export async function assertUserAuthenticatedAndApproved(
  authData: AuthData | undefined,
): Promise<ApprovedCaller> {
  const { token } = assertAuthenticated(authData);
  const authUser = await assertUserEmailVerified(authData);
  const claimedUid = token["x-hasura-user-id"];
  const approval = await nullIfHasuraFails(
    getCallerApproval({ claimedUid, authId: authUser.uid }),
  );

  if (!approval?.isApproved) {
    console.error("User is not approved", claimedUid);
    throw new https.HttpsError("unauthenticated", "unauthenticated");
  }

  return { authUser, uidLinkedToAuthId: approval.uidLinkedToAuthId };
}
