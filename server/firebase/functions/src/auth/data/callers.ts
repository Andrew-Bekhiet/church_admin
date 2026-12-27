import { hasuraDataOrThrow } from "../../platform/hasura/hasura_data_or_throw";
import { AdminOnEntry } from "../domain/caller_manages_scopes";

export interface CallerGrants {
  uid: string;
  permissions: string[];
  adminOn: AdminOnEntry[];
}

interface PermissionRow {
  permission: string;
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
