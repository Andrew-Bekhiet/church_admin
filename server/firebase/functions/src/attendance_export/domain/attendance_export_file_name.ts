import { AttendanceExportRequest } from "./attendance_export_request";

const CHARACTERS_NOT_ALLOWED_IN_FILE_NAMES = /[\\/:*?"<>|\p{Cc}]/gu;
/** Arabic letters take two bytes and file systems stop at 255, so the dates always fit. */
const LONGEST_MEETING_NAME = 60;

export function attendanceExportFileName(
  meetingName: string,
  { audience, dayFrom, dayTo }: AttendanceExportRequest,
): string {
  const attendees = {
    onlyPersons: "حضور مخدومين",
    onlyServants: "حضور خدام",
    personsAndServants: "حضور",
  }[audience];
  const fileSafeMeetingName = meetingName
    .replace(CHARACTERS_NOT_ALLOWED_IN_FILE_NAMES, " ")
    .replace(/\s+/g, " ")
    .slice(0, LONGEST_MEETING_NAME)
    .trim();
  const period = dayFrom === dayTo ? dayFrom : `${dayFrom} إلى ${dayTo}`;

  return `${attendees} ${fileSafeMeetingName} ${period}.xlsx`;
}
