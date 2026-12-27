import { Refusal } from "../../platform/pure/refusal";
import { PhotoRequest } from "./photo_request";
import { publicPhotoTables } from "./photo_table";

export interface PhotoAccess {
  canRead: boolean;
  canWrite: boolean;
  personUid: string | null;
}

export const NO_PHOTO_ACCESS: PhotoAccess = { canRead: false, canWrite: false, personUid: null };

export function assertAccessAllowsPhotoRequest(
  { action, table, id }: PhotoRequest,
  access: PhotoAccess,
  callerUid: string | null,
): void {
  const isPublic = publicPhotoTables.some((publicTable) => publicTable === table);
  const isAllowed = action === "read" ? access.canRead || isPublic : access.canWrite;

  if (!isAllowed) throw new Refusal("not-found", `Object with id ${id} in table ${table} was not found`);

  const isPhotoOfAnotherUser = table === "persons" && (access.personUid ?? callerUid) !== callerUid;

  if (action !== "read" && isPhotoOfAnotherUser) {
    throw new Refusal("permission-denied", "You can only upload your own photo");
  }
}
