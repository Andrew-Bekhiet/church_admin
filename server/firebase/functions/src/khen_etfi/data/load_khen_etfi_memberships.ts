import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";
import { KhenEtfiCohortId } from "../domain/khen_etfi_membership";

export const LIVE_CLASS_MEMBERSHIP_FILTER = `
  person: { deletedAt: { _isNull: true } }
  class: { deletedAt: { _isNull: true } }
`;

export async function isMemberOfCohort(
  personId: string,
  cohort: KhenEtfiCohortId,
): Promise<boolean> {
  const { rootField, cohortIdColumn, extraFilter } = membershipSourceOf(cohort);
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiIsMemberOfCohort($personId: uuid!, $cohortId: uuid!) {
          ${rootField}(
            where: {
              personId: { _eq: $personId }
              ${cohortIdColumn}: { _eq: $cohortId }
              ${extraFilter}
            }
            limit: 1
          ) {
            personId
          }
        }
      `,
      variables: { personId, cohortId: cohort.id },
      operationName: "khenEtfiIsMemberOfCohort",
    }),
  );

  return (data[rootField] as unknown[]).length > 0;
}

function membershipSourceOf(cohort: KhenEtfiCohortId) {
  switch (cohort.kind) {
    case "service":
      return { rootField: "personsServices", cohortIdColumn: "serviceId", extraFilter: "" };
    case "group":
      return { rootField: "personsGroups", cohortIdColumn: "groupId", extraFilter: "" };
    case "class":
      return {
        rootField: "classesPersons",
        cohortIdColumn: "classId",
        extraFilter: LIVE_CLASS_MEMBERSHIP_FILTER,
      };
  }
}

export async function currentClassIdsOfPerson(personId: string): Promise<string[]> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiCurrentClassIdsOfPerson($personId: uuid!) {
          classesPersons(
            where: { personId: { _eq: $personId } ${LIVE_CLASS_MEMBERSHIP_FILTER} }
          ) {
            classId
          }
        }
      `,
      variables: { personId },
      operationName: "khenEtfiCurrentClassIdsOfPerson",
    }),
  );

  return (data["classesPersons"] as { classId: string }[]).map((row) => row.classId);
}

export async function currentMemberIdsOfClass(classId: string): Promise<string[]> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiCurrentMemberIdsOfClass($classId: uuid!) {
          classesPersons(
            where: { classId: { _eq: $classId } ${LIVE_CLASS_MEMBERSHIP_FILTER} }
          ) {
            personId
          }
        }
      `,
      variables: { classId },
      operationName: "khenEtfiCurrentMemberIdsOfClass",
    }),
  );

  return (data["classesPersons"] as { personId: string }[]).map((row) => row.personId);
}
