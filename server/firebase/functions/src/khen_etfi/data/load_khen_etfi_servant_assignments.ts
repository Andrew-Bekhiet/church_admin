import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";
import { KhenEtfiAssignmentHolder } from "../domain/khen_etfi_assignment_holder";
import { ServantAssignmentRecord } from "../domain/khen_etfi_servant_assignment";
import { APPROVED_PERMISSION } from "../domain/khen_etfi_user_source_rows";

export const ADMIN_ON_SCOPE_FIELDS = `
  adminOnService
  serviceGender
  serviceStudyYear
  serviceAllowEdit
  serviceAdminOnUsers
  adminOnGroup
  groupAllowEdit
  groupAdminOnUsers
`;

export interface AdminOnScopeRow {
  adminOnService: string | null;
  serviceGender: boolean | null;
  serviceStudyYear: number | null;
  serviceAllowEdit: boolean | null;
  serviceAdminOnUsers: boolean | null;
  adminOnGroup: string | null;
  groupAllowEdit: boolean | null;
  groupAdminOnUsers: boolean | null;
}

interface AdminOnRow extends AdminOnScopeRow {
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
            ${ADMIN_ON_SCOPE_FIELDS}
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

  if (row === null) return null;

  const servant = {
    userType: row.user.userType,
    personId: row.user.person?.id ?? null,
    approved: row.user.permissions.length > 0,
  };

  return servantAssignmentOn(servant, row);
}

export function servantAssignmentOn(
  servant: KhenEtfiAssignmentHolder,
  row: AdminOnScopeRow,
): ServantAssignmentRecord {
  const common = {
    servant,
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
