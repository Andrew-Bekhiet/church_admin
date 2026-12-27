import { https } from "firebase-functions/v2";
import { answeringRefusals } from "../platform/callables/answering_refusals";
import { assertUserAuthenticatedAndApproved } from "../platform/callables/assert_caller";
import { authorizedPhotoPath } from "./application/authorized_photo_path";
import { signPhotoUrl } from "./data/photo_files";
import { photoRequestOrRefusal } from "./domain/photo_request";

export const getDownloadUrl = https.onCall<Record<string, unknown>>({}, answeringRefusals(async ({ auth, data }) => {
  const { uidLinkedToAuthId } = await assertUserAuthenticatedAndApproved(auth);
  const request = photoRequestOrRefusal("read", data);
  const path = await authorizedPhotoPath(request, uidLinkedToAuthId);

  return signPhotoUrl({ action: "read", path, contentType: request.contentType });
}));
