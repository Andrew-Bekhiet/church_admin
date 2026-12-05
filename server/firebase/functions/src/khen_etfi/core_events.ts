import { https } from "firebase-functions/v2";
import { DateTime } from "luxon";
import { errorMessageOf } from "../error_message_of";
import { hasuraAdminSecret } from "../secrets";
import { applyCoreEventOnce } from "./application/apply_core_event_once";
import { CoreEventOutcome, coreEvent } from "./domain/core_event";
import { isSignedByCoreWithinTolerance } from "./domain/core_event_signature";
import { khenEtfiCoreEventsSecret } from "./secrets";

const STATUS_BY_OUTCOME: Record<CoreEventOutcome, number> = {
  applied: 200,
  recorded: 200,
  already_recorded: 200,
  ignored: 200,
  malformed: 400,
};

export const coreEvents = https.onRequest(
  { secrets: [hasuraAdminSecret, khenEtfiCoreEventsSecret] },
  async (req, res) => {
    const configuredSecret = khenEtfiCoreEventsSecret.value();

    if (!configuredSecret) {
      console.error(
        "KHEN_ETFI_CORE_EVENTS_SECRET is not configured, rejecting request",
      );
      res.status(401).send();

      return;
    }

    const now = DateTime.now();

    if (
      !isSignedByCoreWithinTolerance({
        rawBody: req.rawBody,
        timestampHeader: req.header("X-Core-Timestamp"),
        signatureHeader: req.header("X-Core-Signature"),
        secret: configuredSecret,
        nowSeconds: now.toSeconds(),
      })
    ) {
      console.error("Khen Etfi message with an invalid signature or timestamp");
      res.status(401).send();

      return;
    }

    const parsedEvent = coreEvent.safeParse(jsonOrUndefined(req.rawBody));

    if (!parsedEvent.success) {
      console.error("Malformed Khen Etfi message", parsedEvent.error.issues);
      res.status(400).send();

      return;
    }

    const event = parsedEvent.data;

    try {
      const outcome = await applyCoreEventOnce(event, now);

      if (outcome === "malformed") {
        console.error("Malformed Khen Etfi message data", event.id, event.type);
      }

      res.status(STATUS_BY_OUTCOME[outcome]).send();
    } catch (e) {
      console.error(
        "Failed to apply a Khen Etfi message, the Core will retry",
        event.id,
        event.type,
        errorMessageOf(e),
      );
      res.status(500).send();
    }
  },
);

function jsonOrUndefined(rawBody: Buffer): unknown {
  try {
    return JSON.parse(rawBody.toString("utf8"));
  } catch {
    return undefined;
  }
}
