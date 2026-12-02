import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";
import { PushTarget, distinctPushTargetsOf } from "../../push/push_target";
import { KhenEtfiPush } from "../domain/khen_etfi_push";

export async function pushTargetsOfKhenEtfiRecipients(
  recipients: KhenEtfiPush["recipients"],
): Promise<PushTarget[]> {
  const recipientAuthIds = recipients.uids ?? [];
  const recipientConditions = [
    { authId: { _in: recipientAuthIds } },
    ...(recipients.permission === undefined
      ? []
      : [{ permissions: { permission: { _eq: recipients.permission } } }]),
  ];
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiPushTargets($recipients: [AuthUsersDataBoolExp!]!) {
          authUsersData(where: { _or: $recipients }) {
            fcmTokens {
              kind
              token
            }
          }
        }
      `,
      variables: { recipients: recipientConditions },
      operationName: "khenEtfiPushTargets",
    }),
  );
  const users: { fcmTokens: PushTarget[] }[] = data["authUsersData"];

  return distinctPushTargetsOf(users.flatMap((user) => user.fcmTokens));
}
