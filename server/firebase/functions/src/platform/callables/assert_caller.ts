import { getAuth, UserRecord } from "firebase-admin/auth";
import { https } from "firebase-functions/v2";
import { AuthData } from "firebase-functions/v2/tasks";
import { CallerGrants, getCallerApproval, getCallerGrants } from "../../auth/data/callers";
import { nullIfHasuraFails } from "../hasura/null_if_hasura_fails";

export interface ApprovedCaller {
  authUser: UserRecord;
  uidLinkedToAuthId: string | null;
}

export function defaultHasuraClaims(hasuraUID: string) {
  return {
    "x-hasura-user-id": hasuraUID,
    "x-hasura-default-role": "user",
    "x-hasura-allowed-roles": ["user"],
  };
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

export async function assertUserCanOnboard(
  authData: AuthData | undefined,
): Promise<CallerGrants> {
  const authUser = await assertUserEmailVerified(authData);
  const caller = await nullIfHasuraFails(getCallerGrants(authUser.uid));

  if (
    !caller?.permissions.includes("approved") ||
    (!caller.permissions.includes("manageAllUsers") &&
      !caller.permissions.includes("onboardUsers"))
  ) {
    console.error("User cannot onboard accounts", authUser.uid);
    throw new https.HttpsError("permission-denied", "permission-denied");
  }

  return caller;
}
