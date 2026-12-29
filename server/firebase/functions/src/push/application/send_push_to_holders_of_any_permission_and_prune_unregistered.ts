import { getPushTargetsForAnyOfPermissions } from "../data/push_targets";
import { PushPayload } from "../domain/push_payload";
import { PushTarget } from "../domain/push_target";
import {
  PushDelivery,
  SendPushMessages,
  sendPushToTargetsAndPruneUnregistered,
} from "./send_push_to_targets_and_prune_unregistered";

export async function sendPushToHoldersOfAnyPermissionAndPruneUnregistered({
  permissions,
  buildPayload,
  send,
  deleteTargets,
}: {
  permissions: string[];
  buildPayload: () => PushPayload | Promise<PushPayload>;
  send?: SendPushMessages;
  deleteTargets?: (targets: PushTarget[]) => Promise<void>;
}): Promise<PushDelivery> {
  return sendPushToTargetsAndPruneUnregistered({
    targets: await getPushTargetsForAnyOfPermissions(permissions),
    buildPayload,
    send,
    deleteTargets,
  });
}
