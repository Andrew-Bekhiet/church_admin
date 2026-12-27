import {
  SendPushMessages,
  messageFor,
  sendWithFirebaseMessaging,
  unregisteredTargets,
} from "../data/firebase_messages";
import { deletePushTargetsOfAnyOwner } from "../data/push_targets";
import { PushPayload } from "../domain/push_payload";
import { PushTarget } from "../domain/push_target";

export type { SendPushMessages };

export interface PushDelivery {
  targetCount: number;
  messageIds: string[];
  deliveryErrors: unknown[];
}

export async function sendPushToTargetsAndPruneUnregistered({
  targets,
  buildPayload,
  send = sendWithFirebaseMessaging,
  deleteTargets = deletePushTargetsOfAnyOwner,
}: {
  targets: PushTarget[];
  buildPayload: () => PushPayload | Promise<PushPayload>;
  send?: SendPushMessages;
  deleteTargets?: (targets: PushTarget[]) => Promise<void>;
}): Promise<PushDelivery> {
  if (targets.length === 0) {
    return { targetCount: 0, messageIds: [], deliveryErrors: [] };
  }

  const payload = await buildPayload();
  const response = await send(
    targets.map((target) => messageFor(target, payload)),
  );

  try {
    await deleteTargets(
      unregisteredTargets(targets, response.responses),
    );
  } catch (e) {
    console.error("Failed to prune unregistered push targets", e);
  }

  return {
    targetCount: targets.length,
    messageIds: response.responses.flatMap((r) => r.messageId ?? []),
    deliveryErrors: response.responses
      .filter((r) => !r.success)
      .map((r) => r.error),
  };
}
