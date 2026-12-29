import { getStorage } from "firebase-admin/storage";
import { storageBucket } from "firebase-functions/params";
import { https } from "firebase-functions/v2";
import { AuthData } from "firebase-functions/v2/tasks";
import { assertUserAuthenticatedAndApproved } from "../platform/callables/assert_caller";
import { HasuraRefusal } from "../platform/hasura/hasura_data_or_throw";
import { nullIfHasuraFails } from "../platform/hasura/null_if_hasura_fails";
import {
  getPersonIdOfUser,
  getPhotoAccess,
  PhotoAccess,
  photoOwnerNotFound,
  updatePhotoTime,
} from "./data/photos";
import { PhotoTable, photoTables, publicPhotoTables } from "./domain/photo_table";

const expiryWindowMillis = 1000 * 60 * 5;
const NO_ACCESS: PhotoAccess = { canRead: false, canWrite: false, personUid: null };

export const deletePhoto = https.onCall({}, async (req) => {
  const { data, auth } = req;

  const { path, table, id, hasuraUID } = await _authenticateStorageRequest(
    data,
    auth,
    "delete",
  );

  console.log("Deleting photo", { table, id, hasuraUID });

  await getStorage().bucket(storageBucket.value()).file(path)
    .delete();

  const [objectTable, objectId] = path.split("/");
  await clearPhotoTime(objectTable as PhotoTable, objectId);

  return true;
});

export const getDownloadUrl = https.onCall({}, async (req) => {
  const { data, auth } = req;

  const { path, contentType } = await _authenticateStorageRequest(
    data,
    auth,
    "read",
  );

  return (
    await getStorage()
      .bucket(storageBucket.value())
      .file(path)
      .getSignedUrl({
        expires: Date.now() + expiryWindowMillis,
        version: "v4",
        action: "read",
        contentType: contentType,
      })
  )[0];
});

export const getUploadUrl = https.onCall({}, async (req) => {
  const { data, auth } = req;

  const { path, contentType } = await _authenticateStorageRequest(
    data,
    auth,
    "write",
  );

  return (
    await getStorage()
      .bucket(storageBucket.value())
      .file(path)
      .getSignedUrl({
        expires: Date.now() + expiryWindowMillis,
        version: "v4",
        action: "write",
        contentType: contentType,
      })
  )[0];
});

async function _authenticateStorageRequest(
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  data: any,
  context: AuthData | undefined,
  action: "write" | "read" | "delete",
): Promise<{
  path: string;
  contentType: string;
  id: string;
  table: string;
  hasuraUID: string | null;
}> {
  try {
    const { authUser, uidLinkedToAuthId } = await assertUserAuthenticatedAndApproved(context);

    const { table: _table, id: _id, contentType: _contentType } = data;
    if (_table == null || _id == null) {
      throw new https.HttpsError(
        "invalid-argument",
        "'table' and 'id' parameters must be supplied",
      );
    }

    if (typeof _table !== "string") {
      throw new https.HttpsError("invalid-argument", "'table' must be string");
    }

    if (typeof _id !== "string") {
      throw new https.HttpsError("invalid-argument", "'id' must be string");
    }

    if (
      action != "delete" &&
      _contentType != null &&
      typeof _contentType !== "string"
    ) {
      throw new https.HttpsError(
        "invalid-argument",
        "'contentType' must be string",
      );
    }

    if (!photoTables.find((t) => t == _table)) {
      throw new https.HttpsError(
        "invalid-argument",
        "'table' must be one of " + JSON.stringify(photoTables),
      );
    }

    const {
      _table: table,
      _id: id,
      _contentType: contentType,
    } = { _table, _id, _contentType };

    console.log({ "currentUser.uid": authUser.uid });

    const hasuraUID = uidLinkedToAuthId;

    console.log({ hasuraUID, table, id, action });

    const userCanAccessPhoto = await getPhotoAccessOrNone(
      table as PhotoTable,
      id,
      hasuraUID,
    );

    const isReadingPublicPhoto = publicPhotoTables.some((t) => t == table);
    const canRead = action == "read" &&
      (userCanAccessPhoto.canRead || isReadingPublicPhoto);
    const canWrite = (action == "write" || action == "delete") &&
      userCanAccessPhoto.canWrite;

    if (!canRead && !canWrite) {
      throw new https.HttpsError(
        "not-found",
        `Object with id ${id} in table ${table} was not found`,
      );
    }

    if (
      table == "persons" &&
      (action == "write" || action == "delete") &&
      (userCanAccessPhoto.personUid ?? hasuraUID) != hasuraUID
    ) {
      throw new https.HttpsError(
        "permission-denied",
        "You can only upload your own photo",
      );
    }

    const path = table == "users"
      ? "persons/" + (await getRequestedUserPersonId(id))
      : table + "/" + id;

    return { path, contentType, table, id, hasuraUID };
  } catch (e) {
    console.error(e);
    console.dir(e, { depth: 4 });
    throw e;
  }
}

async function getPhotoAccessOrNone(
  table: PhotoTable,
  id: string,
  uid: string | null,
): Promise<PhotoAccess> {
  if (table === "users") return { canRead: true, canWrite: id === uid, personUid: null };
  if (uid === null) return NO_ACCESS;

  return await nullIfHasuraFails(getPhotoAccess({ table, id, uid })) ?? NO_ACCESS;
}

async function clearPhotoTime(table: PhotoTable, id: string): Promise<void> {
  try {
    await updatePhotoTime(table, id, null);
  } catch (e) {
    console.error(e);

    throw e instanceof HasuraRefusal ? photoOwnerNotFound(table, id, e.graphqlErrors) : e;
  }
}

async function getRequestedUserPersonId(userId: string): Promise<string> {
  const personId = await nullIfHasuraFails(getPersonIdOfUser(userId));

  if (personId == null) {
    throw new https.HttpsError(
      "not-found",
      `User with id ${userId} has no linked person`,
    );
  }

  return personId;
}
