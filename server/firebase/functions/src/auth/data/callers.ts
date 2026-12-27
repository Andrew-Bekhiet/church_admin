import { hasuraDataOrThrow } from "../../platform/hasura/hasura_data_or_throw";
import { AdminOnEntry } from "../domain/caller_manages_scopes";

export interface CallerApproval {
  isApproved: boolean;
  uidLinkedToAuthId: string | null;
}

export interface CallerGrants {
  uid: string;
  permissions: string[];
  adminOn: AdminOnEntry[];
}

interface PermissionRow {
  permission: string;
}

export async function getCallerApproval(
  { claimedUid, authId }: { claimedUid: string; authId: string },
): Promise<CallerApproval> {
  const data = await hasuraDataOrThrow({
    query: `
      query getCallerApproval($claimedUid: uuid!, $authId: String!) {
        userOfClaimedUid: authUsersData(where: { uid: { _eq: $claimedUid } }, limit: 1) {
          permissions {
            permission
          }
        }
        userOfAuthId: authUsersData(where: { authId: { _eq: $authId } }, limit: 1) {
          uid
        }
      }
    `,
    variables: { claimedUid, authId },
    operationName: "getCallerApproval",
  });
  const permissions: PermissionRow[] = data["userOfClaimedUid"][0]?.["permissions"] ?? [];

  return {
    isApproved: permissions.some(({ permission }) => permission === "approved"),
    uidLinkedToAuthId: data["userOfAuthId"][0]?.["uid"] ?? null,
  };
}

export async function getCallerGrants(authId: string): Promise<CallerGrants | null> {
  const data = await hasuraDataOrThrow({
    query: `
      query getCallerGrants($authId: String!) {
        authUsersData(where: { authId: { _eq: $authId } }, limit: 1) {
          uid
          permissions {
            permission
          }
          adminOn {
            adminOnArea
            adminOnService
            adminOnGroup
            serviceStudyYear
            serviceGender
            areaAllowEdit
            areaAllowExport
            areaAdminOnUsers
            serviceAllowEdit
            serviceAllowExport
            serviceAllowRecordAttendance
            serviceAllowRecordServantsAttendance
            serviceWriteRelatedFamilies
            serviceAdminOnUsers
            groupAllowEdit
            groupAllowExport
            groupAllowRecordAttendance
            groupAllowRecordServantsAttendance
            groupWriteRelatedFamilies
            groupAdminOnUsers
          }
        }
      }
    `,
    variables: { authId },
    operationName: "getCallerGrants",
  });
  const user: { uid: string; permissions: PermissionRow[]; adminOn: AdminOnEntry[] } | undefined =
    data["authUsersData"][0];

  return user
    ? {
      uid: user.uid,
      permissions: user.permissions.map(({ permission }) => permission),
      adminOn: user.adminOn,
    }
    : null;
}
