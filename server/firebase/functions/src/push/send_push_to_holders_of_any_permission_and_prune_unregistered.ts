import { getPushTargetsForAnyOfPermissions } from "../hasura_interface";
import { PushTarget } from "./push_target";
import {
  PushDelivery,
  PushPayload,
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
