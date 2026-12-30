import { https } from "firebase-functions/v2";
import { type DateTime } from "luxon";
import { getCallerScopeInfo } from "../../hasura_interface";
import {
  fetchAttendanceRecords,
  fetchExportedMeetingAsUser,
} from "../data/fetch_attendance_records";
import { AttendanceExportRequest } from "../domain/attendance_export_request";
import {
  attendanceReportOf,
  nothingToExportReasonIn,
} from "../domain/attendance_report";
import { scopesExportableBy } from "../domain/scopes_exportable_by";
import { buildAttendanceWorkbook } from "../workbook/attendance_workbook";

const CHARACTERS_NOT_ALLOWED_IN_FILE_NAMES = /[\\/:*?"<>|\p{Cc}]/gu;
/** File systems stop at 255 bytes, and everything around the name takes 58 at most. */
const LONGEST_MEETING_NAME_BYTES = 120;

export interface AttendanceExport {
  fileName: string;
  content: Buffer;
}

export async function createAttendanceExportAsUser(
  uid: string,
  request: AttendanceExportRequest,
  exportedAt: DateTime<true>,
): Promise<AttendanceExport> {
  const [meeting, callerGrants] = await Promise.all([
    fetchExportedMeetingAsUser(uid, request.meetingId),
    getCallerScopeInfo(uid),
  ]);
  const exportableScopes = meeting
    ? scopesExportableBy(callerGrants, meeting)
    : [];

  if (!meeting || exportableScopes.length === 0) {
    throw new https.HttpsError(
      "permission-denied",
      "User does not have permission to export the attendance of this meeting",
    );
  }

  const report = attendanceReportOf({
    meeting,
    request,
    exportableScopes,
    records: await fetchAttendanceRecords(uid, meeting, request),
  });

  const nothingToExportReason = nothingToExportReasonIn(report);
  if (nothingToExportReason) {
    throw new https.HttpsError(
      "failed-precondition",
      "There is no attendance to export",
      { reason: nothingToExportReason },
    );
  }

  return {
    fileName: attendanceExportFileName(meeting.name, request),
    content: await buildAttendanceWorkbook(report, exportedAt.toISO()),
  };
}

function attendanceExportFileName(
  meetingName: string,
  { audience, dayFrom, dayTo }: AttendanceExportRequest,
): string {
  const exportedPeople = {
    onlyPersons: "حضور مخدومين",
    onlyServants: "حضور خدام",
    personsAndServants: "حضور",
  }[audience];
  const fileSafeMeetingName = keepWholeCharactersWithin(
    LONGEST_MEETING_NAME_BYTES,
    meetingName
      .replace(CHARACTERS_NOT_ALLOWED_IN_FILE_NAMES, " ")
      .replace(/\s+/g, " "),
  ).trim();
  const period = dayFrom === dayTo ? dayFrom : `${dayFrom} إلى ${dayTo}`;

  return `${exportedPeople} ${fileSafeMeetingName} ${period}.xlsx`;
}

function keepWholeCharactersWithin(bytesLimit: number, text: string): string {
  let kept = "";
  for (const character of text) {
    if (Buffer.byteLength(kept + character) > bytesLimit) return kept;

    kept += character;
  }

  return kept;
}
