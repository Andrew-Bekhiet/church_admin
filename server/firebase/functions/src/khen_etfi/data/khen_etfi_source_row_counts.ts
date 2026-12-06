import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";
import { KhenEtfiSyncKind } from "../domain/khen_etfi_record";
import { HUMAN_USER_TYPE } from "../domain/khen_etfi_user";
import {
  APPROVED_PERMISSION,
  MANAGE_ALL_USERS_PERMISSION,
  READ_ALL_DATA_PERMISSION,
  WRITE_ALL_DATA_PERMISSION,
} from "../domain/khen_etfi_user_source_rows";
import {
  ASSIGNABLE_USER_FILTER,
  SENDABLE_SERVANT_ASSIGNMENT_FILTER,
} from "./khen_etfi_source_records";
import { LIVE_CLASS_MEMBERSHIP_FILTER } from "./load_khen_etfi_memberships";

const READS_ALL_DATA = "{ permissions: { permission: { _eq: $readAllData } } }";
const HOLDS_ALL_THREE_CHURCH_WIDE_GRANTS = `{
  _and: [
    ${READS_ALL_DATA}
    { permissions: { permission: { _eq: $writeAllData } } }
    { permissions: { permission: { _eq: $manageAllUsers } } }
  ]
}`;

function countOf(alias: string, rootField: string, where = ""): string {
  return `
    ${alias}: ${rootField}Aggregate${where && `(where: { ${where} })`} {
      aggregate {
        count
      }
    }
  `;
}

export async function khenEtfiSourceRowCountsByKind(): Promise<Record<KhenEtfiSyncKind, number>> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiSourceRowCounts(
          $humanUserType: String!
          $approved: String!
          $readAllData: String!
          $writeAllData: String!
          $manageAllUsers: String!
        ) {
          ${countOf("persons", "persons")}
          ${countOf("services", "services")}
          ${countOf("groups", "groups")}
          ${countOf("classes", "classes")}
          ${countOf("users", "authUsersData", "userType: { _eq: $humanUserType }, authId: { _isNull: false }, person: {}")}
          ${countOf("serviceMemberships", "personsServices")}
          ${countOf("groupMemberships", "personsGroups")}
          ${countOf("classMemberships", "classesPersons", LIVE_CLASS_MEMBERSHIP_FILTER)}
          ${countOf("servantAssignments", "authUsersAdminOn", SENDABLE_SERVANT_ASSIGNMENT_FILTER)}
          ${countOf("priests", "authUsersData", `
            _and: [
              { ${ASSIGNABLE_USER_FILTER} }
              ${HOLDS_ALL_THREE_CHURCH_WIDE_GRANTS}
            ]
          `)}
          ${countOf("churchWideServants", "authUsersData", `
            _and: [
              { ${ASSIGNABLE_USER_FILTER} }
              ${READS_ALL_DATA}
              { _not: ${HOLDS_ALL_THREE_CHURCH_WIDE_GRANTS} }
            ]
          `)}
          ${countOf("liveServices", "services", "deletedAt: { _isNull: true }")}
          ${countOf("liveGroups", "groups", "deletedAt: { _isNull: true }")}
        }
      `,
      variables: {
        humanUserType: HUMAN_USER_TYPE,
        approved: APPROVED_PERMISSION,
        readAllData: READ_ALL_DATA_PERMISSION,
        writeAllData: WRITE_ALL_DATA_PERMISSION,
        manageAllUsers: MANAGE_ALL_USERS_PERMISSION,
      },
      operationName: "khenEtfiSourceRowCounts",
    }),
  );
  const count = (alias: string): number => data[alias].aggregate.count;
  const churchWideServantAssignments = count("churchWideServants") *
    (count("liveServices") + count("liveGroups"));

  return {
    person: count("persons"),
    cohort: count("services") + count("groups") + count("classes"),
    user: count("users"),
    assignment: count("serviceMemberships") + count("groupMemberships") + count("classMemberships") +
      count("servantAssignments") + count("priests") + churchWideServantAssignments,
  };
}
