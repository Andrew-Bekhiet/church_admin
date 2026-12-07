import { z } from "zod";
import { ClassRecord, GroupRecord, ServiceRecord } from "./khen_etfi_cohort";

export const sourceRowId = z.object({ id: z.string() });

const serviceSourceRow = z.object({
  id: z.string(),
  name: z.string(),
  study_year_from_id: z.number().nullable(),
  study_year_to_id: z.number().nullable(),
});

const groupSourceRow = z.object({ id: z.string(), name: z.string() });

const classSourceRow = z.object({
  id: z.string(),
  name: z.string(),
  service_id: z.string(),
  service_study_year: z.number(),
  service_study_year_to: z.number(),
});

export function deletedServiceOf(row: unknown): ServiceRecord {
  const service = serviceSourceRow.parse(row);

  return {
    id: service.id,
    name: service.name,
    studyYearFrom: service.study_year_from_id,
    studyYearTo: service.study_year_to_id,
    deleted: true,
  };
}

export function deletedGroupOf(row: unknown): GroupRecord {
  const group = groupSourceRow.parse(row);

  return { id: group.id, name: group.name, deleted: true };
}

export function deletedClassOf(row: unknown): ClassRecord {
  const schoolClass = classSourceRow.parse(row);

  return {
    id: schoolClass.id,
    name: schoolClass.name,
    serviceId: schoolClass.service_id,
    studyYearFrom: schoolClass.service_study_year,
    studyYearTo: schoolClass.service_study_year_to,
    deleted: true,
  };
}
