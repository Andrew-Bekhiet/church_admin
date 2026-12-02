import { defineSecret } from "firebase-functions/params";

export const khenEtfiCoreUrl = defineSecret("KHEN_ETFI_CORE_URL");

export const khenEtfiIntegrationKey = defineSecret("KHEN_ETFI_INTEGRATION_KEY");

export const khenEtfiSyncWebhookSecret = defineSecret(
  "KHEN_ETFI_SYNC_WEBHOOK_SECRET",
);
