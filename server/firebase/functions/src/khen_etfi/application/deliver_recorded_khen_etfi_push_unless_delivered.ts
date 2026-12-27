import { DateTime } from "luxon";
import {
  SendPushMessages,
  sendPushToTargetsAndPruneUnregistered,
} from "../../push/application/send_push_to_targets_and_prune_unregistered";
import { khenEtfiBotUid } from "../data/khen_etfi_bot";
import {
  claimKhenEtfiPushUnlessSent,
  releaseKhenEtfiPushClaim,
  unsentKhenEtfiPushOf,
} from "../data/khen_etfi_pushes";
import { pushTargetsOfKhenEtfiRecipients } from "../data/push_targets_of_khen_etfi_recipients";
import { khenEtfiPushPayloadOf } from "../domain/khen_etfi_push";

export async function deliverRecordedKhenEtfiPushUnlessDelivered(
  pushId: string,
  now: DateTime,
  send: SendPushMessages,
): Promise<void> {
  const push = await unsentKhenEtfiPushOf(pushId);

  if (push === null) return;

  const senderUid = await khenEtfiBotUid();
  const targets = await pushTargetsOfKhenEtfiRecipients(push.recipients);

  if (!await claimKhenEtfiPushUnlessSent(pushId, now)) return;

  const { targetCount, deliveryErrors } = await sendPushToTargetsAndPruneUnregistered({
    targets,
    buildPayload: () => khenEtfiPushPayloadOf(push, senderUid),
    send,
  }).catch(async (error: unknown) => {
    await releaseKhenEtfiPushClaim(pushId);
    throw error;
  });

  if (targetCount === 0) {
    console.warn("No device to send the Khen Etfi push to", pushId, push.code);
  }

  if (deliveryErrors.length > 0) {
    console.error("Failed to deliver some Khen Etfi pushes", pushId, deliveryErrors.length);
  }
}
