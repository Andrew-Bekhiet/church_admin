import { hasuraDataOrThrow } from "../../platform/hasura/hasura_data_or_throw";
import { canonicalEmail } from "../domain/canonical_email";

export interface ClaimableUser {
  uid: string;
  authId: string | null;
}

export async function getUidOfAuthId(authId: string): Promise<string | null> {
  const data = await hasuraDataOrThrow({
    query: `
      query getUidOfAuthId($authId: String!) {
        authUsersData(where: { authId: { _eq: $authId } }, limit: 1) {
          uid
        }
      }
    `,
    variables: { authId },
    operationName: "getUidOfAuthId",
  });

  return data["authUsersData"][0]?.["uid"] ?? null;
}

export async function getUserName(uid: string): Promise<string | null> {
  const data = await hasuraDataOrThrow({
    query: `
      query getUserName($uid: uuid!) {
        authUsersDataByPk(uid: $uid) {
          name
        }
      }
    `,
    variables: { uid },
    operationName: "getUserName",
  });

  return data["authUsersDataByPk"]?.["name"] ?? null;
}

export async function tryClaimInvitation({
  code,
  authId,
  email,
}: {
  code: string;
  authId: string;
  email: string;
}): Promise<{ uid: string } | null> {
  const data = await hasuraDataOrThrow({
    query: `
      mutation claimInvitation($code: String!, $authId: String!, $email: String!) {
        authClaimInvitation(args: { p_code: $code, p_auth_id: $authId, p_email: $email }) {
          uid
        }
      }
    `,
    variables: { code, authId, email: canonicalEmail(email) },
    operationName: "claimInvitation",
  });

  return data["authClaimInvitation"][0] ?? null;
}

export async function findUserByEmail(email: string): Promise<ClaimableUser | null> {
  const data = await hasuraDataOrThrow({
    query: `
      query findUserByEmail($email: String!) {
        authUsersData(where: { email: { _eq: $email } }, limit: 1) {
          uid
          authId
        }
      }
    `,
    variables: { email: canonicalEmail(email) },
    operationName: "findUserByEmail",
  });

  return data["authUsersData"][0] ?? null;
}

export async function tryLinkAuthAccount(
  { uid, authId }: { uid: string; authId: string },
): Promise<boolean> {
  const data = await hasuraDataOrThrow({
    query: `
      mutation linkAuthAccount($uid: uuid!, $authId: String!) {
        updateAuthUsersData(
          where: { uid: { _eq: $uid }, authId: { _isNull: true } }
          _set: { authId: $authId }
        ) {
          affectedRows
        }
      }
    `,
    variables: { uid, authId },
    operationName: "linkAuthAccount",
  });

  return data["updateAuthUsersData"]["affectedRows"] === 1;
}

export async function releaseUserAccount(uid: string): Promise<void> {
  const data = await hasuraDataOrThrow({
    query: `
      mutation releaseUserAccount($uid: uuid!) {
        deleteAuthUsersPermissions(where: { uid: { _eq: $uid } }) {
          affectedRows
        }
        deleteAuthUsersAdminOn(where: { uid: { _eq: $uid } }) {
          affectedRows
        }
        updateAuthUsersData(where: { uid: { _eq: $uid } }, _set: { authId: null }) {
          affectedRows
        }
      }
    `,
    variables: { uid },
    operationName: "releaseUserAccount",
  });

  if (data["updateAuthUsersData"]["affectedRows"] !== 1) {
    throw new Error(`Could not detach the Firebase account from ${uid}`);
  }
}
