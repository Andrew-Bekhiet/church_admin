import { https } from "firebase-functions/v2";
import { sendWithFirebaseMessaging } from "../push/send_push_to_targets_and_prune_unregistered";
import { hasuraAdminSecret, khenEtfiSyncWebhookSecret } from "../secrets";
import { khenEtfiPushDeliveryWebhook } from "./khen_etfi_push_delivery_webhook";

export const sendKhenEtfiPushes = https.onRequest(
  { secrets: [hasuraAdminSecret, khenEtfiSyncWebhookSecret] },
  khenEtfiPushDeliveryWebhook(sendWithFirebaseMessaging),
);
