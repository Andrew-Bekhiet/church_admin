import { isSameSecret } from "../../platform/pure/is_same_secret";
import { khenEtfiSyncWebhookSecret } from "../../platform/secrets";

export function isKhenEtfiSyncSecretOrLogsWhyNot(received: string | undefined): boolean {
  const configuredSecret = khenEtfiSyncWebhookSecret.value();

  if (!configuredSecret) {
    console.error(
      "KHEN_ETFI_SYNC_WEBHOOK_SECRET is not configured, rejecting request",
    );

    return false;
  }

  if (isSameSecret(received, configuredSecret)) return true;

  console.error("Invalid or missing Khen Etfi sync webhook secret");

  return false;
}
