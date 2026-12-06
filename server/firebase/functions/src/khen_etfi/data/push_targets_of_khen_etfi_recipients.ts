import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";
import { PushTarget, distinctPushTargetsOf } from "../../push/push_target";
import { KhenEtfiPermissionHolder, holdsKhenEtfiPermission } from "../domain/khen_etfi_permission_holder";
import { KhenEtfiPush } from "../domain/khen_etfi_push";
import {
  KhenEtfiServantPermission,
  isKhenEtfiServantPermission,
} from "../domain/khen_etfi_servant_assignment";
import {
  APPROVED_PERMISSION,
  PERMISSIONS_DECIDING_ASSIGNMENTS,
  READ_ALL_DATA_PERMISSION,
} from "../domain/khen_etfi_user_source_rows";
import { GRANT_HOLDER_FIELDS, GrantHolderRow, grantHolderOf } from "./load_khen_etfi_church_wide_grants";
import { ADMIN_ON_SCOPE_FIELDS, AdminOnScopeRow, servantAssignmentOn } from "./load_khen_etfi_servant_assignments";

interface ApprovedRecipientRow extends GrantHolderRow {
  authId: string | null;
  adminOn: AdminOnScopeRow[];
  fcmTokens: PushTarget[];
}

export async function pushTargetsOfKhenEtfiRecipients(
  recipients: KhenEtfiPush["recipients"],
): Promise<PushTarget[]> {
  const namedAuthIds = recipients.uids ?? [];
  const permission = khenEtfiPermissionOrNull(recipients.permission);
  const candidates = await loadApprovedRecipientCandidates(namedAuthIds, permission);
  const isNamed = (user: ApprovedRecipientRow) =>
    user.authId !== null && namedAuthIds.includes(user.authId);
  const holdsThePermission = (user: ApprovedRecipientRow) =>
    permission !== null && holdsKhenEtfiPermission(permissionHolderOf(user), permission);
  const recipientUsers = candidates.filter((user) => isNamed(user) || holdsThePermission(user));

  return distinctPushTargetsOf(recipientUsers.flatMap((user) => user.fcmTokens));
}

function khenEtfiPermissionOrNull(permission: string | undefined): KhenEtfiServantPermission | null {
  if (permission === undefined) return null;

  if (isKhenEtfiServantPermission(permission)) return permission;

  console.warn("A Khen Etfi push names a permission the Core does not give", permission);

  return null;
}

async function loadApprovedRecipientCandidates(
  namedAuthIds: string[],
  permission: KhenEtfiServantPermission | null,
): Promise<ApprovedRecipientRow[]> {
  const anyPermissionHolder = [
    { adminOn: {} },
    { permissions: { permission: { _eq: READ_ALL_DATA_PERMISSION } } },
  ];
  const candidateConditions = [
    { authId: { _in: namedAuthIds } },
    ...(permission === null ? [] : anyPermissionHolder),
  ];
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiPushRecipients(
          $approved: String!
          $candidates: [AuthUsersDataBoolExp!]!
          $permissions: [String!]!
        ) {
          authUsersData(
            where: { permissions: { permission: { _eq: $approved } }, _or: $candidates }
          ) {
            ${GRANT_HOLDER_FIELDS}
            authId
            adminOn {
              ${ADMIN_ON_SCOPE_FIELDS}
            }
            fcmTokens {
              kind
              token
            }
          }
        }
      `,
      variables: {
        approved: APPROVED_PERMISSION,
        candidates: candidateConditions,
        permissions: PERMISSIONS_DECIDING_ASSIGNMENTS,
      },
      operationName: "khenEtfiPushRecipients",
    }),
  );

  return data["authUsersData"];
}

function permissionHolderOf(user: ApprovedRecipientRow): KhenEtfiPermissionHolder {
  const churchWideGrantHolder = grantHolderOf(user);

  return {
    churchWideGrantHolder,
    servantAssignments: user.adminOn.map((row) => servantAssignmentOn(churchWideGrantHolder, row)),
  };
}
