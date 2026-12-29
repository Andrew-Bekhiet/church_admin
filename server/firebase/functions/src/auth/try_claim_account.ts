import { https } from "firebase-functions/v2";
import { answeringRefusals } from "../platform/callables/answering_refusals";
import { assertUserEmailVerified } from "../platform/callables/assert_caller";
import { claimUserByEmail } from "./application/claim_user_by_email";

export const tryClaimAccount = https.onCall({}, answeringRefusals(async ({ auth }) => {
  await claimUserByEmail(await assertUserEmailVerified(auth));
}));
