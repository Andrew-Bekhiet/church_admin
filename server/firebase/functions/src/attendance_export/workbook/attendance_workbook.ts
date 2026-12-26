import { printedPageHeaderFooter } from "write-excel-file/features";
import writeExcelFile from "write-excel-file/node";
import { type Attendee, type AttendanceReport, type Servant } from "../domain/attendance_report";
import {
  NO_STUDY_YEAR,
  personGenderLabel,
  servedGendersLabel,
  servedStudyYearsLabel,
} from "../domain/attendance_wording";
import { attendanceLogSheet } from "./attendance_log_sheet";
import { type IdentityColumn } from "./attendee_columns";
import { attendeeSheet } from "./attendee_sheet";
import { cachedFormulaResults } from "./cached_formula_results";
import { printLayouts } from "./print_layout";
import { rightToLeftText } from "./right_to_left_text";
import { summarySheet } from "./summary_sheet";

const PERSON_COLUMNS: IdentityColumn<Attendee>[] = [
  {
    header: "السنة الدراسية",
    width: 17,
    textOf: ({ studyYear }) => studyYear?.name ?? NO_STUDY_YEAR,
  },
  { header: "النوع", width: 10, textOf: ({ isMale }) => personGenderLabel(isMale) },
];

export async function buildAttendanceWorkbook(
  report: AttendanceReport,
  exportedAt: string,
): Promise<Buffer> {
  const { persons, servants } = report;
  const sheets = [
    summarySheet(report, exportedAt),
    ...(persons.length === 0 ? [] : [attendeeSheet(report, {
      sheetName: "المخدومين",
      identityBand: "بيانات المخدوم",
      columnsAfterName: PERSON_COLUMNS,
      attendees: persons,
    })]),
    ...(servants.length === 0 ? [] : [attendeeSheet(report, {
      sheetName: "الخدام",
      identityBand: "المسؤول عنه في هذا الاجتماع",
      columnsAfterName: servedScopeColumnsOf(report),
      attendees: servants,
    })]),
    attendanceLogSheet(report),
  ];

  return writeExcelFile(sheets.map(({ sheet }) => sheet), {
    fontFamily: "Arial",
    fontSize: 11,
    features: [
      cachedFormulaResults(sheets.map(({ liveCounts }) => liveCounts)),
      printLayouts(
        sheets.map(({ sheet, printLayout }) => ({ sheetName: sheet.sheet, printLayout })),
      ),
      printedPageHeaderFooter,
      rightToLeftText,
    ],
  }).toBuffer();
}

function servedScopeColumnsOf({
  meeting,
  studyYears,
}: AttendanceReport): IdentityColumn<Servant>[] {
  if (meeting.groupId !== null) return [];

  return [
    {
      header: "السنة الدراسية المسؤول عنها",
      width: 31,
      textOf: ({ servedScopes }) => servedStudyYearsLabel(servedScopes, studyYears),
      isWrapped: true,
    },
    {
      header: "نوع المخدومين المسؤول عنهم",
      width: 15,
      textOf: ({ servedScopes }) => servedGendersLabel(servedScopes),
    },
  ];
}
