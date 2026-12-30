import { DateTime } from "luxon";
import * as XLSX from "xlsx";
import { createAttendanceExportAsUser } from "../../src/attendance_export/application/create_attendance_export_as_user";
import { AttendanceExportRequestSchema } from "../../src/attendance_export/domain/attendance_export_request";

export const PERSONS_SHEET = "المخدومين";
export const SERVANTS_SHEET = "الخدام";
export const LOG_SHEET = "سجل الحضور";
export const SUMMARY_SHEET = "الملخص";

export const EXPORTED_AT = DateTime.fromISO("2026-11-01T10:00:00Z") as DateTime<true>;

export type RequestFixture = { meetingId: string } & Partial<{
  audience: "onlyPersons" | "onlyServants" | "personsAndServants";
  dayFrom: string;
  dayTo: string;
  studyYears: number[];
  isMale: boolean | null;
}>;

export function exportAs(uid: string, request: RequestFixture) {
  return createAttendanceExportAsUser(
    uid,
    AttendanceExportRequestSchema.parse({
      audience: "personsAndServants",
      dayFrom: "2026-10-01",
      dayTo: "2026-10-31",
      ...request,
    }),
    EXPORTED_AT,
  );
}

export async function openExportAs(
  uid: string,
  request: RequestFixture,
): Promise<XLSX.WorkBook> {
  const { content } = await exportAs(uid, request);

  return XLSX.read(content, { cellNF: true, cellStyles: true, bookFiles: true });
}

/** What a reader sees in each cell, row by row. */
export function readDisplayedRows(workbook: XLSX.WorkBook, sheet: string): string[][] {
  return XLSX.utils.sheet_to_json<string[]>(workbook.Sheets[sheet], {
    header: 1,
    raw: false,
    defval: "",
  });
}

export function readDisplayedRow(
  workbook: XLSX.WorkBook,
  sheet: string,
  name: string,
): string[] {
  const row = readDisplayedRows(workbook, sheet).find((cells) => cells[0] === name);
  if (!row) throw new Error(`${name} is not in ${sheet}`);

  return row;
}

export function readNames(workbook: XLSX.WorkBook, sheet: string): string[] {
  const rows = readDisplayedRows(workbook, sheet);
  const headersRowIndex = rows.findIndex(([firstCell]) => firstCell === "الاسم");

  return rows.slice(headersRowIndex + 1).map(([name]) => name);
}
