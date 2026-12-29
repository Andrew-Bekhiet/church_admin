import { HasuraRefusal, hasuraDataOrThrow } from "../../platform/hasura/hasura_data_or_throw";
import { PushTarget, distinctPushTargetsOf } from "../domain/push_target";

const ONE_OWNER_PER_INSTALLATION_ID_INDEX = "users_fcm_tokens_one_owner_per_installation_id_idx";

export async function getPushTargetsForAnyOfPermissions(
  permissions: string[],
): Promise<PushTarget[]> {
  const data = await hasuraDataOrThrow({
    query: `
      query getPushTargetsForAnyOfPermissions($permissions: [String!]!) {
        authUsersData(where: { permissions: { permission: { _in: $permissions } } }) {
          fcmTokens {
            kind
            token
          }
        }
      }
    `,
    variables: { permissions },
    operationName: "getPushTargetsForAnyOfPermissions",
  });

  const users: { fcmTokens: PushTarget[] }[] = data["authUsersData"];

  return distinctPushTargetsOf(users.flatMap((u) => u.fcmTokens));
}

export async function deletePushTargetsOfAnyOwner(
  targets: PushTarget[],
): Promise<void> {
  if (targets.length === 0) {
    return;
  }

  await hasuraDataOrThrow({
    query: `
      mutation deletePushTargetsOfAnyOwner($targets: [UsersFcmTokensBoolExp!]!) {
        deleteUsersFcmTokens(where: { _or: $targets }) {
          affectedRows
        }
      }
    `,
    variables: {
      targets: targets.map(({ kind, token }) => ({
        kind: { _eq: kind },
        token: { _eq: token },
      })),
    },
    operationName: "deletePushTargetsOfAnyOwner",
  });
}

export async function tryClaimFirebaseInstallationFromOlderSessionsReplacingRegistrationTokens(
  uid: string,
  installationId: string,
  sessionStartedAt: Date,
): Promise<boolean> {
  const claimed = await tryClaimFirebaseInstallationOnce(uid, installationId, sessionStartedAt);

  // A concurrent claim from an older session can hold the unique index while
  // this one inserts; it has committed by the time a second attempt runs.
  return claimed || tryClaimFirebaseInstallationOnce(uid, installationId, sessionStartedAt);
}

async function tryClaimFirebaseInstallationOnce(
  uid: string,
  installationId: string,
  sessionStartedAt: Date,
): Promise<boolean> {
  try {
    await hasuraDataOrThrow({
      query: `
        mutation tryClaimFirebaseInstallationFromOlderSessionsReplacingRegistrationTokens(
          $uid: uuid!
          $installationId: String!
          $sessionStartedAt: timestamptz!
          $ownedByAnOlderSession: UsersFcmTokensBoolExp!
        ) {
          deleteInstallationIdFromOlderSessionsOfOtherUsers: deleteUsersFcmTokens(
            where: {
              kind: { _eq: "installation_id" }
              token: { _eq: $installationId }
              uid: { _neq: $uid }
              _and: [$ownedByAnOlderSession]
            }
          ) {
            affectedRows
          }
          deleteRegistrationTokensOfUser: deleteUsersFcmTokens(
            where: { kind: { _eq: "registration_token" }, uid: { _eq: $uid } }
          ) {
            affectedRows
          }
          insertUsersFcmTokensOne(
            object: {
              uid: $uid
              token: $installationId
              kind: "installation_id"
              ownerSessionStartedAt: $sessionStartedAt
            }
            onConflict: {
              constraint: users_fcm_tokens_pkey
              updateColumns: [kind, ownerSessionStartedAt]
              where: $ownedByAnOlderSession
            }
          ) {
            uid
          }
        }
      `,
      variables: {
        uid,
        installationId,
        sessionStartedAt: sessionStartedAt.toISOString(),
        ownedByAnOlderSession: {
          _or: [
            { ownerSessionStartedAt: { _isNull: true } },
            { ownerSessionStartedAt: { _lte: sessionStartedAt.toISOString() } },
          ],
        },
      },
      operationName: "tryClaimFirebaseInstallationFromOlderSessionsReplacingRegistrationTokens",
    });

    return true;
  } catch (e) {
    const aNewerSessionOwnsTheInstallationId = e instanceof HasuraRefusal &&
      e.message.includes(ONE_OWNER_PER_INSTALLATION_ID_INDEX);

    if (aNewerSessionOwnsTheInstallationId) return false;

    throw e;
  }
}
