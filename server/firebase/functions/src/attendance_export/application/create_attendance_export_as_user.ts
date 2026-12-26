import { https } from "firebase-functions/v2";
import { type DateTime } from "luxon";
import { getCallerScopeInfo } from "../../hasura_interface";
import {
  fetchAttendanceRecordsAsUser,
  fetchExportedMeetingAsUser,
} from "../data/fetch_attendance_records_as_user";
import { AttendanceExportRequest } from "../domain/attendance_export_request";
import {
  attendanceReportOf,
  nothingToExportReasonIn,
} from "../domain/attendance_report";
import { scopesExportableBy } from "../domain/scopes_exportable_by";
import { buildAttendanceWorkbook } from "../workbook/attendance_workbook";

const CHARACTERS_NOT_ALLOWED_IN_FILE_NAMES = /[\\/:*?"<>|\p{Cc}]/gu;
/** Arabic letters take two bytes and file systems stop at 255, so the dates always fit. */
const LONGEST_MEETING_NAME = 60;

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
    records: await fetchAttendanceRecordsAsUser(uid, meeting, request),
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
  const fileSafeMeetingName = Array
    .from(
      meetingName
        .replace(CHARACTERS_NOT_ALLOWED_IN_FILE_NAMES, " ")
        .replace(/\s+/g, " "),
    )
    .slice(0, LONGEST_MEETING_NAME)
    .join("")
    .trim();
  const period = dayFrom === dayTo ? dayFrom : `${dayFrom} إلى ${dayTo}`;

  return `${exportedPeople} ${fileSafeMeetingName} ${period}.xlsx`;
}
