import { https } from "firebase-functions/v2";
import { isSameSecret } from "../is_same_secret";
import { hasuraAdminSecret } from "../secrets";
import { khenEtfiSyncHandlersBySourceTable } from "./application/khen_etfi_sync_handlers";
import { KhenEtfiCoreClient } from "./core/khen_etfi_core_client";
import { hasuraTableEvent } from "./domain/hasura_table_event";
import {
  khenEtfiCoreUrl,
  khenEtfiIntegrationKey,
  khenEtfiSyncWebhookSecret,
} from "./secrets";

const HASURA_EVENT_RETRY_TIMEOUT_SECONDS = 540;

export const syncToKhenEtfi = https.onRequest(
  {
    secrets: [
      hasuraAdminSecret,
      khenEtfiCoreUrl,
      khenEtfiIntegrationKey,
      khenEtfiSyncWebhookSecret,
    ],
    timeoutSeconds: HASURA_EVENT_RETRY_TIMEOUT_SECONDS,
  },
  async (req, res) => {
    const configuredSecret = khenEtfiSyncWebhookSecret.value();

    if (!configuredSecret) {
      console.error(
        "KHEN_ETFI_SYNC_WEBHOOK_SECRET is not configured, rejecting request",
      );
      res.status(401).send();

      return;
    }

    if (!isSameSecret(req.header("X-Khen-Etfi-Sync-Secret"), configuredSecret)) {
      console.error("Invalid or missing Khen Etfi sync webhook secret");
      res.status(401).send();

      return;
    }

    const parsedEvent = hasuraTableEvent.safeParse(req.body);

    if (!parsedEvent.success) {
      console.error("Malformed Hasura event", parsedEvent.error.issues);
      res.status(400).send();

      return;
    }

    const event = parsedEvent.data;
    const handlers = khenEtfiSyncHandlersBySourceTable.get(event.sourceTable);

    if (!handlers) {
      console.warn("No Khen Etfi sync for table", event.sourceTable);
      res.status(200).send();

      return;
    }

    try {
      const core = KhenEtfiCoreClient.fromSecrets();

      for (const handler of handlers) {
        await handler(event, core);
      }
    } catch (e) {
      console.error(
        "Failed to sync a change to Khen Etfi, Hasura will retry",
        event.triggerName,
        messageWithoutRequestDetailsOf(e),
      );
      res.status(503).send();

      return;
    }

    res.status(200).send();
  },
);

function messageWithoutRequestDetailsOf(error: unknown): string {
  return error instanceof Error ? error.message : String(error);
}
