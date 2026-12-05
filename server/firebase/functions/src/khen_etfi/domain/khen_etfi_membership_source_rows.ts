import { z } from "zod";
import { HasuraTableRow } from "./hasura_table_event";

export const personsServiceSourceRow = z.object({
  person_id: z.string(),
  service_id: z.string(),
});

export const personsGroupSourceRow = z.object({
  person_id: z.string(),
  group_id: z.string(),
});

export const PERSON_COLUMNS_DECIDING_CLASS_MEMBERSHIP = [
  "study_year_id",
  "gender",
  "deleted_at",
] as const;

export const CLASS_COLUMNS_DECIDING_CLASS_MEMBERSHIP = [
  "service_id",
  "service_study_year",
  "service_study_year_to",
  "service_gender",
  "deleted_at",
] as const;

export function isNewGoneOrChangedIn(
  oldRow: HasuraTableRow | null,
  newRow: HasuraTableRow | null,
  columns: readonly string[],
): boolean {
  if (oldRow === null || newRow === null) return true;

  return columns.some((column) => oldRow[column] !== newRow[column]);
}
