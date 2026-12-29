import * as admin from "firebase-admin";
import { setGlobalOptions } from "firebase-functions/v2";
import { hasuraAdminSecret } from "./platform/secrets";

admin.initializeApp();

setGlobalOptions({
  region: "europe-west6",
  maxInstances: 1,
  secrets: [hasuraAdminSecret],
});

export * from "./auth/apply_invitation_code";
export * from "./auth/create_user";
export * from "./auth/delete_my_account";
export * from "./auth/before_user_sign_up";
export * from "./auth/try_claim_account";
export * from "./app_download/get_app_download_link";
export * from "./export/export_data";
export * from "./fingerprint/record_fingerprint_punches";
export * from "./khen_etfi/core_events";
export * from "./khen_etfi/reconcile_with_khen_etfi";
export * from "./khen_etfi/send_khen_etfi_pushes";
export * from "./khen_etfi/sync_to_khen_etfi";
export * from "./screen_capture/notify_screen_capture_attempt";
export * from "./study_year_roll/notify_study_year_roll_failure";
export * from "./push/register_firebase_installation";
export * from "./photos/delete_photo";
export * from "./photos/get_download_url";
export * from "./photos/get_upload_url";
export * from "./photos/on_photo_uploaded";
