import { BatchResponse, Message, SendResponse, getMessaging } from "firebase-admin/messaging";
import { PushPayload } from "../domain/push_payload";
import { PushTarget, PushTargetKind } from "../domain/push_target";

export type SendPushMessages = (messages: Message[]) => Promise<BatchResponse>;

const UNREGISTERED_ERROR_CODE_BY_KIND: Record<PushTargetKind, string> = {
  registration_token: "messaging/registration-token-not-registered",
  installation_id: "messaging/installation-id-not-registered",
};

export function sendWithFirebaseMessaging(messages: Message[]): Promise<BatchResponse> {
  return getMessaging().sendEach(messages);
}

export function messageFor(target: PushTarget, payload: PushPayload): Message {
  return target.kind === "installation_id"
    ? { ...payload, fid: target.token }
    : { ...payload, token: target.token };
}

export function unregisteredTargets(
  targets: PushTarget[],
  responses: SendResponse[],
): PushTarget[] {
  return targets.filter(
    (target, index) =>
      responses[index].error?.code === UNREGISTERED_ERROR_CODE_BY_KIND[target.kind],
  );
}
