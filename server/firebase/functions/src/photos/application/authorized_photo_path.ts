import { nullIfHasuraFails } from "../../platform/hasura/null_if_hasura_fails";
import { Refusal } from "../../platform/pure/refusal";
import { getPersonIdOfUser, getPhotoAccess } from "../data/photos";
import { NO_PHOTO_ACCESS, PhotoAccess, assertAccessAllowsPhotoRequest } from "../domain/photo_access";
import { PhotoRequest } from "../domain/photo_request";

export async function authorizedPhotoPath(
  request: PhotoRequest,
  callerUid: string | null,
): Promise<string> {
  const { action, table, id } = request;

  console.log({ hasuraUID: callerUid, table, id, action });
  assertAccessAllowsPhotoRequest(request, await getPhotoAccessOrNone(request, callerUid), callerUid);

  return table === "users" ? `persons/${await getPersonIdOfUserOrRefusal(id)}` : `${table}/${id}`;
}

async function getPhotoAccessOrNone(
  { table, id }: PhotoRequest,
  callerUid: string | null,
): Promise<PhotoAccess> {
  if (table === "users") return { canRead: true, canWrite: id === callerUid, personUid: null };
  if (callerUid === null) return NO_PHOTO_ACCESS;

  return await nullIfHasuraFails(getPhotoAccess({ table, id, uid: callerUid })) ?? NO_PHOTO_ACCESS;
}

async function getPersonIdOfUserOrRefusal(uid: string): Promise<string> {
  const personId = await nullIfHasuraFails(getPersonIdOfUser(uid));

  if (personId == null) throw new Refusal("not-found", `User with id ${uid} has no linked person`);

  return personId;
}
