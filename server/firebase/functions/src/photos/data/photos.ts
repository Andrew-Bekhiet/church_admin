import { https } from "firebase-functions/v2";
import { hasuraDataOrThrow } from "../../platform/hasura/hasura_data_or_throw";
import { PhotoTable } from "../domain/photo_table";

export interface PhotoAccess {
  canRead: boolean;
  canWrite: boolean;
  personUid: string | null;
}

export async function getPhotoAccess(
  { table, id, uid }: { table: Exclude<PhotoTable, "users">; id: string; uid: string },
): Promise<PhotoAccess> {
  const data = await hasuraDataOrThrow({
    query: `
      query checkPermissions($uid: uuid!, $id: uuid!, $table: name, $anyEntityType: String) {
        authUsersPermissionsByEntityId(
          where: {
            _and: [
              { uid: { _eq: $uid } }
              {
                _or: [
                  { _and: [{ table: { _eq: $table } }, { entityId: { _eq: $id } }] }
                  { _and: [{ entityType: { _eq: $anyEntityType } }, { entityId: { _isNull: true } }] }
                ]
              }
            ]
          }
        ) {
          allowEdit
        }
        personsByPk(id: $id) {
          uid
        }
      }
    `,
    variables: { id, uid, table, anyEntityType: "any" },
    operationName: "checkPermissions",
  });
  const grants: { allowEdit: boolean }[] = data["authUsersPermissionsByEntityId"];

  return {
    canRead: grants.length > 0,
    canWrite: grants[0]?.allowEdit === true,
    personUid: data["personsByPk"]?.["uid"] ?? null,
  };
}

export async function getPersonIdOfUser(uid: string): Promise<string | null> {
  const data = await hasuraDataOrThrow({
    query: `
      query getPersonIdFromUser($uid: uuid!) {
        authUsersDataByPk(uid: $uid) {
          person {
            id
          }
        }
      }
    `,
    variables: { uid },
    operationName: "getPersonIdFromUser",
  });

  return data["authUsersDataByPk"]?.["person"]?.["id"] ?? null;
}

export function updatePhotoTime(
  table: PhotoTable,
  id: string,
  time: Date | null,
): Promise<void> {
  return updatePhotoColumn({
    operationName: "updatePhotoTime",
    table,
    id,
    column: "photoUpdatedAt",
    columnType: "timestamptz",
    value: time?.toISOString() ?? null,
  });
}

export function updatePhotoBlurHash(
  table: PhotoTable,
  id: string,
  blurhash: string,
): Promise<void> {
  return updatePhotoColumn({
    operationName: "updatePhotoBlurHash",
    table,
    id,
    column: "blurhash",
    columnType: "String",
    value: blurhash,
  });
}

export function photoOwnerNotFound(
  table: PhotoTable,
  id: string,
  details?: unknown,
): https.HttpsError {
  return new https.HttpsError("not-found", `Object ${id} was not found in ${table}`, details);
}

async function updatePhotoColumn({
  operationName,
  table,
  id,
  column,
  columnType,
  value,
}: {
  operationName: string;
  table: PhotoTable;
  id: string;
  column: "photoUpdatedAt" | "blurhash";
  columnType: "timestamptz" | "String";
  value: string | null;
}): Promise<void> {
  const { mutationField, idColumn } = table === "users"
    ? { mutationField: "updateAuthUsersDataByPk", idColumn: "uid" }
    : {
      mutationField: `update${table[0].toUpperCase()}${table.slice(1)}ByPk`,
      idColumn: "id",
    };
  const data = await hasuraDataOrThrow({
    query: `
      mutation ${operationName}($id: uuid!, $value: ${columnType}) {
        updatedOwner: ${mutationField}(
          pkColumns: { ${idColumn}: $id }
          _set: { ${column}: $value }
        ) {
          ${idColumn}
        }
      }
    `,
    variables: { id, value },
    operationName,
  });

  if (data["updatedOwner"]?.[idColumn] !== id) throw photoOwnerNotFound(table, id);
}
