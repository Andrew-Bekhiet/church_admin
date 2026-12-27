import {
  BatchResponse,
  getMessaging,
  Message,
  SendResponse,
} from "firebase-admin/messaging";
import { deletePushTargetsOfAnyOwner } from "../data/push_targets";
import { PushTarget, PushTargetKind } from "../domain/push_target";

export type PushPayload = Pick<Message, "notification" | "data" | "android" | "apns">;

export type SendPushMessages = (messages: Message[]) => Promise<BatchResponse>;

export interface PushDelivery {
  targetCount: number;
  messageIds: string[];
  deliveryErrors: unknown[];
}

const UNREGISTERED_ERROR_CODE_BY_KIND: Record<PushTargetKind, string> = {
  registration_token: "messaging/registration-token-not-registered",
  installation_id: "messaging/installation-id-not-registered",
};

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

export function sendWithFirebaseMessaging(messages: Message[]): Promise<BatchResponse> {
  return getMessaging().sendEach(messages);
}

function messageFor(target: PushTarget, payload: PushPayload): Message {
  return target.kind === "installation_id"
    ? { ...payload, fid: target.token }
    : { ...payload, token: target.token };
}

function unregisteredTargets(
  targets: PushTarget[],
  responses: SendResponse[],
): PushTarget[] {
  return targets.filter(
    (target, index) =>
      responses[index].error?.code === UNREGISTERED_ERROR_CODE_BY_KIND[target.kind],
  );
}
