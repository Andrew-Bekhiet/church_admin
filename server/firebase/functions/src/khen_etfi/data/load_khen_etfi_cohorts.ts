import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";
import {
  ClassRecord,
  GroupRecord,
  ServiceRecord,
} from "../domain/khen_etfi_cohort";

interface ServiceRow {
  id: string;
  name: string;
  studyYearFromId: number | null;
  studyYearToId: number | null;
  deletedAt: string | null;
}

interface GroupRow {
  id: string;
  name: string;
  deletedAt: string | null;
}

interface ClassRow {
  id: string;
  name: string;
  serviceId: string;
  serviceStudyYear: number;
  serviceStudyYearTo: number;
  deletedAt: string | null;
}

async function rowByPk<Row>(
  operationName: string,
  rootField: string,
  selectedFields: (keyof Row & string)[],
  id: string,
): Promise<Row | null> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query ${operationName}($id: uuid!) {
          ${rootField}(id: $id) {
            ${selectedFields.join(" ")}
          }
        }
      `,
      variables: { id },
      operationName,
    }),
  );

  return data[rootField] ?? null;
}

export async function loadKhenEtfiService(
  serviceId: string,
): Promise<ServiceRecord | null> {
  const service = await rowByPk<ServiceRow>(
    "khenEtfiService",
    "servicesByPk",
    ["id", "name", "studyYearFromId", "studyYearToId", "deletedAt"],
    serviceId,
  );

  return service && {
    id: service.id,
    name: service.name,
    studyYearFrom: service.studyYearFromId,
    studyYearTo: service.studyYearToId,
    deleted: service.deletedAt !== null,
  };
}

export async function loadKhenEtfiGroup(
  groupId: string,
): Promise<GroupRecord | null> {
  const group = await rowByPk<GroupRow>(
    "khenEtfiGroup",
    "groupsByPk",
    ["id", "name", "deletedAt"],
    groupId,
  );

  return group && {
    id: group.id,
    name: group.name,
    deleted: group.deletedAt !== null,
  };
}

export async function loadKhenEtfiClass(
  classId: string,
): Promise<ClassRecord | null> {
  const schoolClass = await rowByPk<ClassRow>(
    "khenEtfiClass",
    "classesByPk",
    [
      "id",
      "name",
      "serviceId",
      "serviceStudyYear",
      "serviceStudyYearTo",
      "deletedAt",
    ],
    classId,
  );

  return schoolClass && {
    id: schoolClass.id,
    name: schoolClass.name,
    serviceId: schoolClass.serviceId,
    studyYearFrom: schoolClass.serviceStudyYear,
    studyYearTo: schoolClass.serviceStudyYearTo,
    deleted: schoolClass.deletedAt !== null,
  };
}
