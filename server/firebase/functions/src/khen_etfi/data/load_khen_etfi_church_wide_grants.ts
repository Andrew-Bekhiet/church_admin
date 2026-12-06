import { DateTime } from "luxon";
import { z } from "zod";
import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";
import {
  ChurchWideCohortId,
  ChurchWideGrantHolder,
  SentChurchWideAssignment,
} from "../domain/khen_etfi_church_wide_assignment";
import {
  CHURCH_WIDE_SERVANT_ASSIGNMENT_REF_PREFIX,
  churchWideServantAssignmentRefPrefixOf,
  priestAssignmentRef,
} from "../domain/khen_etfi_ref";
import {
  APPROVED_PERMISSION,
  CHURCH_WIDE_PERMISSIONS,
  PERMISSIONS_DECIDING_ASSIGNMENTS,
  READ_ALL_DATA_PERMISSION,
} from "../domain/khen_etfi_user_source_rows";

export interface GrantHolderRow {
  uid: string;
  userType: string;
  person: { id: string } | null;
  permissions: { permission: string }[];
}

export const GRANT_HOLDER_FIELDS = `
  uid
  userType
  person {
    id
  }
  permissions(where: { permission: { _in: $permissions } }) {
    permission
  }
`;

const sentAssignmentRow = z.object({
  ref: z.string(),
  payload: z.object({ deleted: z.literal(true).optional() }),
  updatedAt: z.string(),
});

export async function loadChurchWideGrantHolder(
  uid: string,
): Promise<ChurchWideGrantHolder | null> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiChurchWideGrantHolder($uid: uuid!, $permissions: [String!]!) {
          authUsersDataByPk(uid: $uid) {
            ${GRANT_HOLDER_FIELDS}
          }
        }
      `,
      variables: { uid, permissions: PERMISSIONS_DECIDING_ASSIGNMENTS },
      operationName: "khenEtfiChurchWideGrantHolder",
    }),
  );
  const row: GrantHolderRow | null = data["authUsersDataByPk"];

  return row && grantHolderOf(row);
}

export async function loadReadAllDataHolders(): Promise<ChurchWideGrantHolder[]> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiReadAllDataHolders($readAllData: String!, $permissions: [String!]!) {
          authUsersData(
            where: { permissions: { permission: { _eq: $readAllData } } }
            orderBy: { uid: ASC }
          ) {
            ${GRANT_HOLDER_FIELDS}
          }
        }
      `,
      variables: {
        readAllData: READ_ALL_DATA_PERMISSION,
        permissions: PERMISSIONS_DECIDING_ASSIGNMENTS,
      },
      operationName: "khenEtfiReadAllDataHolders",
    }),
  );

  return (data["authUsersData"] as GrantHolderRow[]).map(grantHolderOf);
}

export async function loadLiveChurchWideCohorts(): Promise<ChurchWideCohortId[]> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiLiveChurchWideCohorts {
          services(where: { deletedAt: { _isNull: true } }, orderBy: { id: ASC }) {
            id
          }
          groups(where: { deletedAt: { _isNull: true } }, orderBy: { id: ASC }) {
            id
          }
        }
      `,
      variables: {},
      operationName: "khenEtfiLiveChurchWideCohorts",
    }),
  );

  return [
    ...(data["services"] as { id: string }[]).map(({ id }) => ({ kind: "service" as const, id })),
    ...(data["groups"] as { id: string }[]).map(({ id }) => ({ kind: "group" as const, id })),
  ];
}

export async function churchWideAssignmentsSentFor(uid: string): Promise<SentChurchWideAssignment[]> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiChurchWideAssignmentsSentFor($priestRef: String!, $servantRefPattern: String!) {
          integrationKhenEtfiSyncState(
            where: {
              kind: { _eq: "assignment" }
              _or: [{ ref: { _eq: $priestRef } }, { ref: { _like: $servantRefPattern } }]
            }
          ) {
            ref
            payload
            updatedAt
          }
        }
      `,
      variables: {
        priestRef: priestAssignmentRef(uid),
        servantRefPattern: `${churchWideServantAssignmentRefPrefixOf(uid)}%`,
      },
      operationName: "khenEtfiChurchWideAssignmentsSentFor",
    }),
  );

  return sentChurchWideAssignmentsOf(data["integrationKhenEtfiSyncState"]);
}

export async function churchWideServantAssignmentsSentOn(
  cohortRef: string,
): Promise<SentChurchWideAssignment[]> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiChurchWideServantAssignmentsSentOn($cohortRef: String!, $refPattern: String!) {
          integrationKhenEtfiSyncStateWithRefs(
            where: {
              kind: { _eq: "assignment" }
              cohortRef: { _eq: $cohortRef }
              ref: { _like: $refPattern }
            }
          ) {
            ref
            payload
            updatedAt
          }
        }
      `,
      variables: { cohortRef, refPattern: `${CHURCH_WIDE_SERVANT_ASSIGNMENT_REF_PREFIX}%` },
      operationName: "khenEtfiChurchWideServantAssignmentsSentOn",
    }),
  );

  return sentChurchWideAssignmentsOf(data["integrationKhenEtfiSyncStateWithRefs"]);
}

export function grantHolderOf(row: GrantHolderRow): ChurchWideGrantHolder {
  const held = row.permissions.map(({ permission }) => permission);

  return {
    uid: row.uid,
    userType: row.userType,
    personId: row.person?.id ?? null,
    approved: held.includes(APPROVED_PERMISSION),
    grants: held.filter((permission) => CHURCH_WIDE_PERMISSIONS.includes(permission)),
  };
}

function sentChurchWideAssignmentsOf(rows: unknown[]): SentChurchWideAssignment[] {
  return rows
    .map((row) => sentAssignmentRow.parse(row))
    .map((row) => ({
      ref: row.ref,
      deleted: row.payload.deleted === true,
      updatedAt: DateTime.fromISO(row.updatedAt),
    }));
}
