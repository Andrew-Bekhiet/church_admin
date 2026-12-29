import { defineSecret, defineString } from "firebase-functions/params";

export const hasuraServer = defineString("HASURA_SERVER", {
    description: "The URL of the Hasura server",
});

export const hasuraAdminSecret = defineSecret("HASURA_ADMIN_SECRET", {
    description: "The admin secret for the Hasura server",
});

export const appReleaseBucketName = defineString("APP_RELEASE_GCS_BUCKET", {
    description: "The name of the GCS bucket where app releases are stored",
    default: "church-admin-local-releases",
});

export const khenEtfiCoreUrl = defineSecret("KHEN_ETFI_CORE_URL", {
    description: "The base URL of the Khen Etfi Core, without /v1/integration",
});

export const khenEtfiIntegrationKey = defineSecret("KHEN_ETFI_INTEGRATION_KEY", {
    description: "The key the Khen Etfi Core gave this church for its integration API",
});

export const khenEtfiSyncWebhookSecret = defineSecret("KHEN_ETFI_SYNC_WEBHOOK_SECRET", {
    description: "The secret Hasura's Khen Etfi sync event triggers send to syncToKhenEtfi",
});

export const khenEtfiCoreEventsSecret = defineSecret("KHEN_ETFI_CORE_EVENTS_SECRET", {
    description: "The secret the Khen Etfi Core signs the messages it sends to coreEvents with",
});
