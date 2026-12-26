import { type FileContent, type SheetOptions } from "write-excel-file/node";
import { type AttendanceReport } from "../domain/attendance_report";
import { longArabicDate } from "./excel_date_time";

const LONGEST_PRINTED_MEETING_NAME = 100;

export function periodLabelOf({ request, heldDays }: AttendanceReport): string {
  return request.dayFrom === request.dayTo
    ? longArabicDate(heldDays[0])
    : `من ${longArabicDate(request.dayFrom)} إلى ${longArabicDate(request.dayTo)}`;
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
