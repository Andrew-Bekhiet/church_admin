import type { Response } from "express";
import type { Request } from "firebase-functions/v2/https";
import { DateTime } from "luxon";
import { isSameSecret } from "../is_same_secret";
import { SendPushMessages } from "../push/send_push_to_targets_and_prune_unregistered";
import { deliverRecordedKhenEtfiPush } from "./application/deliver_recorded_khen_etfi_push";
import { hasuraTableEvent } from "./domain/hasura_table_event";
import { khenEtfiSyncWebhookSecret } from "./secrets";

export function khenEtfiPushDeliveryWebhook(send: SendPushMessages) {
  return async (req: Request, res: Response): Promise<void> => {
    const configuredSecret = khenEtfiSyncWebhookSecret.value();

    if (!configuredSecret) {
      console.error(
        "KHEN_ETFI_SYNC_WEBHOOK_SECRET is not configured, rejecting request",
      );
      res.status(401).send();

      return;
    }

    if (!isSameSecret(req.header("X-Khen-Etfi-Sync-Secret"), configuredSecret)) {
      console.error("Invalid or missing Khen Etfi push delivery webhook secret");
      res.status(401).send();

      return;
    }

    const parsedEvent = hasuraTableEvent.safeParse(req.body);

    if (!parsedEvent.success || parsedEvent.data.newRow === null) {
      console.error("Malformed Hasura event for a Khen Etfi push");
      res.status(400).send();

      return;
    }

    try {
      await deliverRecordedKhenEtfiPush(parsedEvent.data.newRow, DateTime.now(), send);
    } catch (e) {
      console.error(
        "Failed to deliver a Khen Etfi push, Hasura will retry",
        e instanceof Error ? e.message : String(e),
      );
      res.status(503).send();

      return;
    }

    res.status(200).send();
  };
}
