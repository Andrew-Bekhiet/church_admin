import { z } from "zod";
import { KhenEtfiPersonFields } from "./khen_etfi_person";

export type PersonSourceRow = z.infer<typeof personSourceRow>;

export const personSourceRow = z.object({
  id: z.string(),
  name: z.string(),
  gender: z.boolean().nullable(),
  birthdate: z.string().nullable(),
  study_year_id: z.number().nullable(),
  family_id: z.string().nullable(),
  person_type_id: z.string().nullable(),
  deleted_at: z.string().nullable(),
});

export const contactSourceRow = z.object({
  person_id: z.string().nullable(),
  family_id: z.string().nullable(),
});

export function deletedPersonFieldsOf(
  row: PersonSourceRow,
  isFamilyAdmin: boolean,
): KhenEtfiPersonFields {
  return {
    id: row.id,
    name: row.name,
    gender: row.gender,
    birthdate: row.birthdate,
    studyYear: row.study_year_id,
    familyId: row.family_id,
    isFamilyAdmin,
    deleted: true,
  };
}

export function changesFamilyTypeOrDeletion(
  oldRow: PersonSourceRow | null,
  newRow: PersonSourceRow | null,
): boolean {
  return oldRow?.family_id !== newRow?.family_id ||
    oldRow?.person_type_id !== newRow?.person_type_id ||
    oldRow?.deleted_at !== newRow?.deleted_at;
}
