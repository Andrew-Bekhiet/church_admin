import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";
import { ServantAssignmentRecord } from "../domain/khen_etfi_servant_assignment";
import { APPROVED_PERMISSION } from "../domain/khen_etfi_user_source_rows";

interface AdminOnRow {
  adminOnService: string | null;
  serviceGender: boolean | null;
  serviceStudyYear: number | null;
  serviceAllowEdit: boolean | null;
  serviceAdminOnUsers: boolean | null;
  adminOnGroup: string | null;
  groupAllowEdit: boolean | null;
  groupAdminOnUsers: boolean | null;
  user: { userType: string; person: { id: string } | null; permissions: unknown[] };
}

export async function loadServantAssignment(
  permissionId: string,
): Promise<ServantAssignmentRecord | null> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiServantAssignment($permissionId: uuid!, $approved: String!) {
          authUsersAdminOnByPk(permissionId: $permissionId) {
            adminOnService
            serviceGender
            serviceStudyYear
            serviceAllowEdit
            serviceAdminOnUsers
            adminOnGroup
            groupAllowEdit
            groupAdminOnUsers
            user {
              userType
              person {
                id
              }
              permissions(where: { permission: { _eq: $approved } }) {
                permission
              }
            }
          }
        }
      `,
      variables: { permissionId, approved: APPROVED_PERMISSION },
      operationName: "khenEtfiServantAssignment",
    }),
  );
  const row: AdminOnRow | null = data["authUsersAdminOnByPk"];

  return row && servantAssignmentOf(row);
}

function servantAssignmentOf(row: AdminOnRow): ServantAssignmentRecord {
  const common = {
    servant: {
      userType: row.user.userType,
      personId: row.user.person?.id ?? null,
      approved: row.user.permissions.length > 0,
    },
    serviceGender: row.serviceGender,
    serviceStudyYear: row.serviceStudyYear,
  };

  if (row.adminOnService !== null) {
    return {
      ...common,
      cohort: { kind: "service", id: row.adminOnService },
      allowEdit: row.serviceAllowEdit ?? false,
      adminOnUsers: row.serviceAdminOnUsers ?? false,
    };
  }

  if (row.adminOnGroup !== null) {
    return {
      ...common,
      cohort: { kind: "group", id: row.adminOnGroup },
      allowEdit: row.groupAllowEdit ?? false,
      adminOnUsers: row.groupAdminOnUsers ?? false,
    };
  }

  return { ...common, cohort: null, allowEdit: false, adminOnUsers: false };
}

export async function servantAssignmentPermissionIdsOfUser(uid: string): Promise<string[]> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiServantAssignmentPermissionIdsOfUser($uid: uuid!) {
          authUsersAdminOn(where: { uid: { _eq: $uid } }, orderBy: { permissionId: ASC }) {
            permissionId
          }
        }
      `,
      variables: { uid },
      operationName: "khenEtfiServantAssignmentPermissionIdsOfUser",
    }),
  );

  return (data["authUsersAdminOn"] as { permissionId: string }[])
    .map((row) => row.permissionId);
}
