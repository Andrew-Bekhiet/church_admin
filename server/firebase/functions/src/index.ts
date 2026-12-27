import * as admin from "firebase-admin";
import { setGlobalOptions } from "firebase-functions/v2";
import { hasuraAdminSecret } from "./platform/secrets";

admin.initializeApp();

setGlobalOptions({
  region: "europe-west6",
  maxInstances: 1,
  secrets: [hasuraAdminSecret],
});

export { getAppDownloadLink } from "./app_download/get_app_download_link";
export { applyInvitationCode } from "./auth/apply_invitation_code";
export { beforeUserSignUp } from "./auth/before_user_sign_up";
export { createUser } from "./auth/create_user";
export { deleteMyAccount } from "./auth/delete_my_account";
export { tryClaimAccount } from "./auth/try_claim_account";
export { exportData } from "./export/export_data";
export { recordFingerprintPunches } from "./fingerprint/record_fingerprint_punches";
export { coreEvents } from "./khen_etfi/core_events";
export {
  reconcileKhenEtfiCohorts,
  reconcileKhenEtfiPersons,
  reconcileKhenEtfiUsers,
  reconcileKhenEtfiAssignments,
  resendKhenEtfiSacramentDatesAndForgetOldMessages,
} from "./khen_etfi/reconcile_with_khen_etfi";
export { sendKhenEtfiPushes } from "./khen_etfi/send_khen_etfi_pushes";
export { syncToKhenEtfi } from "./khen_etfi/sync_to_khen_etfi";
export { deletePhoto } from "./photos/delete_photo";
export { getDownloadUrl } from "./photos/get_download_url";
export { getUploadUrl } from "./photos/get_upload_url";
export { onPhotoUploaded } from "./photos/on_photo_uploaded";
export { registerFirebaseInstallation } from "./push/register_firebase_installation";
export { notifyScreenCaptureAttempt } from "./screen_capture/notify_screen_capture_attempt";
export { notifyStudyYearRollFailure } from "./study_year_roll/notify_study_year_roll_failure";
