import * as admin from "firebase-admin";
import { setGlobalOptions } from "firebase-functions/v2";
import { hasuraAdminSecret } from "./secrets";

admin.initializeApp();

setGlobalOptions({
  region: "europe-west6",
  maxInstances: 1,
  secrets: [hasuraAdminSecret],
});

export * from "./attendance_export/export_attendance";
export * from "./auth/apply_invitation_code";
export * from "./auth/create_user";
export * from "./auth/delete_my_account";
export * from "./auth/triggers";
export * from "./auth/try_claim_account";
export * from "./download_app";
export * from "./export/export";
export * from "./fingerprint/record_fingerprint_punches";
export * from "./khen_etfi/core_events";
export * from "./khen_etfi/reconcile_with_khen_etfi";
export * from "./khen_etfi/send_khen_etfi_pushes";
export * from "./khen_etfi/sync_to_khen_etfi";
export * from "./notify_screen_capture_attempt";
export * from "./notify_study_year_roll_failure";
export * from "./register_firebase_installation";
export * from "./storage_proxy";
export * from "./storage_triggers";
