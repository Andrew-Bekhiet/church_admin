import { https } from "firebase-functions/v2";
import * as z from "zod";
import { assertUserAuthenticated } from "../platform/callables/assert_caller";
import { hasuraAdminSecret } from "../platform/secrets";
import { tryApplyInvitationCode } from "./application/try_apply_invitation_code";
import { tryRecordInvitationAttempt } from "./data/invitation_attempt_limiter";
import { InviteCode } from "./domain/invitation_code_normalizer";

const ApplyInvitationCodeRequest = z.object({ code: InviteCode });

export const applyInvitationCode = https.onCall<
  z.infer<typeof ApplyInvitationCodeRequest>
>({ secrets: [hasuraAdminSecret] }, async (request) => {
  const authUser = await assertUserAuthenticated(request.auth);

  if (!await tryRecordInvitationAttempt(authUser.uid)) {
    throw new https.HttpsError("resource-exhausted", "Invitation-code attempt limit exceeded");
  }

  const requestData = ApplyInvitationCodeRequest.safeParse(request.data);
  if (!requestData.success) {
    throw new https.HttpsError(
      "invalid-argument",
      "Invalid request data",
      requestData.error.issues,
    );
  }

  if (!await tryApplyInvitationCode(requestData.data.code, authUser)) {
    throw new https.HttpsError("not-found", "not-found");
  }
});
