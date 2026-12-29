import { defineSecret } from "firebase-functions/params";
import { https } from "firebase-functions/v2";
import { DateTime } from "luxon";
import { isSameSecret } from "../platform/pure/is_same_secret";
import { hasuraAdminSecret } from "../platform/secrets";
import {
  FingerprintPunchesReport,
  recordFingerprintPunchesAndMarkSynced,
} from "./application/record_fingerprint_punches_and_mark_synced";
import { fingerprintPunchesRequest } from "./domain/fingerprint_punches_request";

const fingerprintSyncSecret = defineSecret("FINGERPRINT_SYNC_SECRET");

export const recordFingerprintPunches = https.onRequest(
  { secrets: [hasuraAdminSecret, fingerprintSyncSecret] },
  async (req, res) => {
    const configuredSecret = fingerprintSyncSecret.value();

    if (!configuredSecret) {
      console.error(
        "FINGERPRINT_SYNC_SECRET is not configured, rejecting request",
      );
      res.status(401).send();

      return;
    }

    if (
      !isSameSecret(req.header("X-Fingerprint-Sync-Secret"), configuredSecret)
    ) {
      console.error("Invalid or missing fingerprint sync secret");
      res.status(401).send();

      return;
    }

    const requestData = fingerprintPunchesRequest.safeParse(req.body);

    if (!requestData.success) {
      console.error("Malformed fingerprint punches request", requestData.error);
      res.status(400).send();

      return;
    }

    let report: FingerprintPunchesReport;

    try {
      report = await recordFingerprintPunchesAndMarkSynced(
        requestData.data,
        DateTime.now(),
      );
    } catch (e) {
      console.error("Failed to record fingerprint punches", e);
      res.status(500).send();

      return;
    }

    res.status(200).json(report);
  },
);
