import { DateTime } from "luxon";
import { type FileContent, type SheetOptions } from "write-excel-file/node";
import { type AttendanceReport } from "../domain/attendance_report";

const LONGEST_PRINTED_MEETING_NAME = 100;

export function periodLabelOf({
  request: { dayFrom, dayTo },
}: AttendanceReport): string {
  return dayFrom === dayTo
    ? longArabicDate(dayFrom)
    : `من ${longArabicDate(dayFrom)} إلى ${longArabicDate(dayTo)}`;
}

export function printedHeaderAndFooterOf(
  report: AttendanceReport,
  sheetName: string,
): Pick<SheetOptions<FileContent>, "printedPageHeader" | "printedPageFooter"> {
  const meetingName = report.meeting.name
    .slice(0, LONGEST_PRINTED_MEETING_NAME)
    .replace(/&/g, "&&");

  return {
    printedPageHeader: {
      center: `${meetingName} - ${sheetName} - ${periodLabelOf(report)}`,
    },
    printedPageFooter: { center: "&P / &N" },
  };
}

export function longArabicDate(isoDay: string): string {
  return DateTime.fromISO(isoDay, { zone: "utc" })
    .reconfigure({ locale: "ar-EG", numberingSystem: "latn" })
    .toFormat("d MMMM yyyy");
}
