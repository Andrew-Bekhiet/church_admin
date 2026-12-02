import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";
import { KhenEtfiUserRecord } from "../domain/khen_etfi_user";
import { APPROVED_PERMISSION } from "../domain/khen_etfi_user_source_rows";

interface UserRow {
  userType: string;
  person: { id: string } | null;
  permissions: unknown[];
}

export async function loadKhenEtfiUser(
  authId: string,
): Promise<KhenEtfiUserRecord | null> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiUser($authId: String!, $approved: String!) {
          authUsersData(where: { authId: { _eq: $authId } }) {
            userType
            person {
              id
            }
            permissions(where: { permission: { _eq: $approved } }) {
              permission
            }
          }
        }
      `,
      variables: { authId, approved: APPROVED_PERMISSION },
      operationName: "khenEtfiUser",
    }),
  );
  const [user]: UserRow[] = data["authUsersData"];

  return user
    ? {
      userType: user.userType,
      personId: user.person?.id ?? null,
      approved: user.permissions.length > 0,
    }
    : null;
}

export async function authIdOfUser(uid: string): Promise<string | null> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiUserAuthId($uid: uuid!) {
          authUsersDataByPk(uid: $uid) {
            authId
          }
        }
      `,
      variables: { uid },
      operationName: "khenEtfiUserAuthId",
    }),
  );

  return data["authUsersDataByPk"]?.authId ?? null;
}
