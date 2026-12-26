import { AttendanceReport } from "./attendance_report";

export type NothingToExportReason = "no-attendance-days" | "no-matching-people";

export function nothingToExportReasonIn({
  heldDays,
  persons,
  servants,
}: AttendanceReport): NothingToExportReason | null {
  if (heldDays.length === 0) return "no-attendance-days";

  return persons.length + servants.length === 0 ? "no-matching-people" : null;
}
