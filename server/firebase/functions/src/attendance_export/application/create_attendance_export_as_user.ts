import { https } from "firebase-functions/v2";
import { type DateTime } from "luxon";
import { getCallerScopeInfo } from "../../hasura_interface";
import { fetchAttendanceRecordsAsUser } from "../data/fetch_attendance_records_as_user";
import { fetchExportedMeetingAsUser } from "../data/fetch_exported_meeting_as_user";
import { attendanceExportFileName } from "../domain/attendance_export_file_name";
import { AttendanceExportRequest } from "../domain/attendance_export_request";
import { attendanceReportOf } from "../domain/attendance_report";
import { nothingToExportReasonIn } from "../domain/nothing_to_export_reason";
import { scopesExportableBy } from "../domain/scopes_exportable_by";
import { buildAttendanceWorkbook } from "../workbook/attendance_workbook";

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
