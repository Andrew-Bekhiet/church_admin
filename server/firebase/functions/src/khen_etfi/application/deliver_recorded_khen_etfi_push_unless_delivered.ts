import { DateTime } from "luxon";
import {
  SendPushMessages,
  sendPushToTargetsAndPruneUnregistered,
} from "../../push/send_push_to_targets_and_prune_unregistered";
import { khenEtfiBotUid } from "../data/khen_etfi_bot";
import {
  claimCoreEventUnlessApplied,
  releaseCoreEventClaim,
} from "../data/khen_etfi_core_events_inbox";
import { pushTargetsOfKhenEtfiRecipients } from "../data/push_targets_of_khen_etfi_recipients";
import { HasuraTableRow } from "../domain/hasura_table_event";
import { PUSH_SEND_TYPE, khenEtfiPushPayloadOf, pushRequested } from "../domain/khen_etfi_push";

export async function deliverRecordedKhenEtfiPushUnlessDelivered(
  inboxRow: HasuraTableRow,
  now: DateTime,
  send: SendPushMessages,
): Promise<void> {
  if (inboxRow.type !== PUSH_SEND_TYPE) return;

  const eventId = String(inboxRow.id);
  const push = pushRequested.parse(inboxRow.data);
  const senderUid = await khenEtfiBotUid();
  const targets = await pushTargetsOfKhenEtfiRecipients(push.recipients);

  if (!await claimCoreEventUnlessApplied(eventId, now)) return;

  const { targetCount, deliveryErrors } = await sendPushToTargetsAndPruneUnregistered({
    targets,
    buildPayload: () => khenEtfiPushPayloadOf(push, senderUid),
    send,
  }).catch(async (error: unknown) => {
    await releaseCoreEventClaim(eventId);
    throw error;
  });

  if (targetCount === 0) {
    console.warn("No device to send the Khen Etfi push to", eventId, push.code);
  }

  if (deliveryErrors.length > 0) {
    console.error("Failed to deliver some Khen Etfi pushes", eventId, deliveryErrors.length);
  }
}
