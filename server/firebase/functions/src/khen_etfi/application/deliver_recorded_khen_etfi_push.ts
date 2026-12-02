import { DateTime } from "luxon";
import {
  SendPushMessages,
  sendPushToTargetsAndPruneUnregistered,
} from "../../push/send_push_to_targets_and_prune_unregistered";
import { khenEtfiAccountUid } from "../data/khen_etfi_account";
import {
  isCoreEventApplied,
  markCoreEventAppliedUnlessApplied,
} from "../data/khen_etfi_core_events_inbox";
import { pushTargetsOfKhenEtfiRecipients } from "../data/push_targets_of_khen_etfi_recipients";
import { HasuraTableRow } from "../domain/hasura_table_event";
import { PUSH_SEND_TYPE, khenEtfiPushPayloadOf, pushRequested } from "../domain/khen_etfi_push";

export async function deliverRecordedKhenEtfiPush(
  inboxRow: HasuraTableRow,
  now: DateTime,
  send: SendPushMessages,
): Promise<void> {
  const eventId = String(inboxRow.id);

  if (inboxRow.type !== PUSH_SEND_TYPE || await isCoreEventApplied(eventId)) return;

  const push = pushRequested.parse(inboxRow.data);
  const senderUid = await khenEtfiAccountUid();
  const { targetCount, deliveryErrors } = await sendPushToTargetsAndPruneUnregistered({
    targets: await pushTargetsOfKhenEtfiRecipients(push.recipients),
    buildPayload: () => khenEtfiPushPayloadOf(push, senderUid),
    send,
  });

  if (targetCount === 0) {
    console.warn("No device to send the Khen Etfi push to", eventId, push.code);
  }

  if (deliveryErrors.length > 0) {
    console.error("Failed to deliver some Khen Etfi pushes", eventId, deliveryErrors.length);
  }

  await markCoreEventAppliedUnlessApplied(eventId, now);
}
