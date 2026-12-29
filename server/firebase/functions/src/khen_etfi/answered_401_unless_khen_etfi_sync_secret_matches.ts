import type { Response } from "express";
import type { Request } from "firebase-functions/v2/https";
import { isSameSecret } from "../platform/pure/is_same_secret";
import { khenEtfiSyncWebhookSecret } from "../platform/secrets";

export function answered401UnlessKhenEtfiSyncSecretMatches(
  req: Request,
  res: Response,
): boolean {
  const configuredSecret = khenEtfiSyncWebhookSecret.value();

  if (!configuredSecret) {
    console.error(
      "KHEN_ETFI_SYNC_WEBHOOK_SECRET is not configured, rejecting request",
    );
    res.status(401).send();

    return true;
  }

  if (!isSameSecret(req.header("X-Khen-Etfi-Sync-Secret"), configuredSecret)) {
    console.error("Invalid or missing Khen Etfi sync webhook secret");
    res.status(401).send();

    return true;
  }

  return false;
}
