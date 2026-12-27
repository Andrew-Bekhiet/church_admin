import { type FileContent, type SheetOptions } from "write-excel-file/node";
import { type AttendanceReport } from "../domain/attendance_report";
import { periodLabelOf } from "./attendance_wording";

const LONGEST_PRINTED_MEETING_NAME = 100;

export function buildPrintedHeaderAndFooter(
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
