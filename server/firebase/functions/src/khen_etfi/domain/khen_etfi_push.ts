import { z } from "zod";
import { PushPayload } from "../../push/application/send_push_to_targets_and_prune_unregistered";

export const PUSH_SEND_TYPE = "push.send";

export type KhenEtfiPush = z.infer<typeof pushRequested>;

export const pushRequested = z.object({
  recipients: z.object({
    uids: z.array(z.string()).optional(),
    permission: z.string().optional(),
  }),
  title: z.string(),
  body: z.string(),
  code: z.string(),
  params: z.record(z.string(), z.unknown()).optional(),
});

export function khenEtfiPushPayloadOf(push: KhenEtfiPush, senderUid: string): PushPayload {
  return {
    notification: { title: push.title, body: push.body },
    data: {
      senderUID: senderUid,
      code: push.code,
      params: JSON.stringify(push.params ?? {}),
    },
  };
}
