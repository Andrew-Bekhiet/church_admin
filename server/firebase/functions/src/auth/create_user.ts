import { https } from "firebase-functions/v2";
import { AuthData } from "firebase-functions/v2/tasks";
import { answeringRefusals } from "../platform/callables/answering_refusals";
import { assertUserEmailVerified } from "../platform/callables/assert_caller";
import { nullIfHasuraFails } from "../platform/hasura/null_if_hasura_fails";
import { hasuraAdminSecret } from "../platform/secrets";
import { createUserLinkedToPerson } from "./application/create_user_linked_to_person";
import { getCallerGrants } from "./data/callers";
import { CallerGrants, canOnboardUsers } from "./domain/caller_grants";
import { createUserRequest } from "./domain/create_user_request";

export const createUser = https.onCall(
  { secrets: [hasuraAdminSecret] },
  answeringRefusals(async (request) => {
    const caller = await assertUserCanOnboard(request.auth);
    const requestData = createUserRequest.safeParse(request.data);

    if (!requestData.success) {
      throw new https.HttpsError(
        "invalid-argument",
        "Invalid request data",
        requestData.error.issues,
      );
    }

    return createUserLinkedToPerson(requestData.data, caller);
  }),
);

async function assertUserCanOnboard(authData: AuthData | undefined): Promise<CallerGrants> {
  const authUser = await assertUserEmailVerified(authData);
  const caller = await nullIfHasuraFails(getCallerGrants(authUser.uid));

  if (!caller || !canOnboardUsers(caller)) {
    console.error("User cannot onboard accounts", authUser.uid);
    throw new https.HttpsError("permission-denied", "permission-denied");
  }

  return caller;
}
