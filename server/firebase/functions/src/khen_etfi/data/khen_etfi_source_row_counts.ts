import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";
import { KhenEtfiSyncKind } from "../domain/khen_etfi_record";
import { FIRST_CORE_STUDY_YEAR, LAST_CORE_STUDY_YEAR } from "../domain/khen_etfi_study_year";
import { HUMAN_USER_TYPE } from "../domain/khen_etfi_user";
import {
  APPROVED_PERMISSION,
  MANAGE_ALL_USERS_PERMISSION,
  READ_ALL_DATA_PERMISSION,
} from "../domain/khen_etfi_user_source_rows";
import { LIVE_CLASS_MEMBERSHIP_FILTER } from "./load_khen_etfi_memberships";

const ASSIGNABLE_USER_FILTER = `
  userType: { _eq: $humanUserType }
  person: {}
  permissions: { permission: { _eq: $approved } }
`;

const SENDABLE_SERVANT_ASSIGNMENT_FILTER = `
  user: { ${ASSIGNABLE_USER_FILTER} }
  _or: [
    { adminOnService: { _isNull: true }, adminOnGroup: { _isNull: false } }
    {
      adminOnService: { _isNull: false }
      _or: [
        { serviceStudyYear: { _isNull: true } }
        {
          serviceStudyYear: {
            _gte: ${FIRST_CORE_STUDY_YEAR}
            _lte: ${LAST_CORE_STUDY_YEAR}
          }
        }
      ]
    }
  ]
`;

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
              { permissions: { permission: { _eq: $manageAllUsers } } }
            ]
          `)}
          ${countOf("churchWideServants", "authUsersData", `
            _and: [
              { ${ASSIGNABLE_USER_FILTER} }
              { permissions: { permission: { _eq: $readAllData } } }
              { _not: { permissions: { permission: { _eq: $manageAllUsers } } } }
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
