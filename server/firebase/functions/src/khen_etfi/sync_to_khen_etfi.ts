import { https } from "firebase-functions/v2";
import { errorMessageOf } from "../error_message_of";
import { hasuraAdminSecret } from "../secrets";
import { answered401UnlessKhenEtfiSyncSecretMatches } from "./answered_401_unless_khen_etfi_sync_secret_matches";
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
    if (answered401UnlessKhenEtfiSyncSecretMatches(req, res)) return;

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
        errorMessageOf(e),
      );
      res.status(503).send();

      return;
    }

    res.status(200).send();
  },
);
