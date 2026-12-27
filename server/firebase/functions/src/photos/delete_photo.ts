import { https } from "firebase-functions/v2";
import { answeringRefusals } from "../platform/callables/answering_refusals";
import { assertUserAuthenticatedAndApproved } from "../platform/callables/assert_caller";
import { authorizedPhotoPath } from "./application/authorized_photo_path";
import { deletePhotoAndClearItsTime } from "./application/delete_photo_and_clear_its_time";
import { photoRequestOrRefusal } from "./domain/photo_request";

export const deletePhoto = https.onCall<Record<string, unknown>>({}, answeringRefusals(async ({ auth, data }) => {
  const { uidLinkedToAuthId } = await assertUserAuthenticatedAndApproved(auth);
  const path = await authorizedPhotoPath(photoRequestOrRefusal("delete", data), uidLinkedToAuthId);

  await deletePhotoAndClearItsTime(path);

  return true;
}));
