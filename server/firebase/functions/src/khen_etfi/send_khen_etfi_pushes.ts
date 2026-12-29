import type { Response } from "express";
import { https } from "firebase-functions/v2";
import type { Request } from "firebase-functions/v2/https";
import { DateTime } from "luxon";
import { z } from "zod";
import { errorMessageOf } from "../platform/pure/error_message_of";
import { SendPushMessages } from "../push/application/send_push_to_targets_and_prune_unregistered";
import { deliverRecordedKhenEtfiPushUnlessDelivered } from "./application/deliver_recorded_khen_etfi_push_unless_delivered";
import { isKhenEtfiSyncSecretOrLogsWhyNot } from "./application/is_khen_etfi_sync_secret_or_logs_why_not";
import { hasuraTableEvent } from "./domain/hasura_table_event";

const recordedPushRow = z.object({ id: z.string() });

export const sendKhenEtfiPushes = https.onRequest(
  (_req, res) => {
    res.status(200).send();
  },
);

export function khenEtfiPushDeliveryWebhook(send: SendPushMessages) {
  return async (req: Request, res: Response): Promise<void> => {
    if (!isKhenEtfiSyncSecretOrLogsWhyNot(req.header("X-Khen-Etfi-Sync-Secret"))) {
      res.status(401).send();

      return;
    }

    const parsedEvent = hasuraTableEvent.safeParse(req.body);
    const parsedPushRow = recordedPushRow.safeParse(parsedEvent.data?.newRow);

    if (!parsedPushRow.success) {
      console.error("Malformed Hasura event for a Khen Etfi push");
      res.status(400).send();

      return;
    }

    try {
      await deliverRecordedKhenEtfiPushUnlessDelivered(parsedPushRow.data.id, DateTime.now(), send);
    } catch (e) {
      console.error(
        "Failed to deliver a Khen Etfi push, Hasura will retry",
        errorMessageOf(e),
      );
      res.status(503).send();

      return;
    }

    res.status(200).send();
  };
}
