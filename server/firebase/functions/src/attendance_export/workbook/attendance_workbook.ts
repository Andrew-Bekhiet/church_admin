import { printedPageHeaderFooter } from "write-excel-file/features";
import writeExcelFile from "write-excel-file/node";
import {
  type AttendanceReport,
  type ReportedPerson,
  type Servant,
} from "../domain/attendance_report";
import {
  groupGendersLabel,
  NO_STUDY_YEAR,
  personGenderLabel,
  studyYearNamesLabel,
} from "../domain/attendance_wording";
import { attendanceLogSheet } from "./attendance_log_sheet";
import { peopleSheet } from "./people_sheet";
import { type IdentityColumn } from "./people_sheet_header";
import { summarySheet } from "./summary_sheet";
import {
  activePaneBelowFrozenRows,
  cachedFormulaResults,
  headersRepeatedOnEachPage,
  linksToOtherSheets,
  pageScaling,
  PERSONS_SHEET,
  rightToLeftText,
  SERVANTS_SHEET,
  type WorkbookSheet,
} from "./workbook_sheet";

const PERSON_COLUMNS: IdentityColumn<ReportedPerson>[] = [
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
  const sheets: WorkbookSheet[] = [
    summarySheet(report, exportedAt),
    ...(persons.length === 0 ? [] : [peopleSheet(report, {
      sheetName: PERSONS_SHEET,
      identityBand: "بيانات المخدوم",
      columnsAfterName: PERSON_COLUMNS,
      people: persons,
    })]),
    ...(servants.length === 0 ? [] : [peopleSheet(report, {
      sheetName: SERVANTS_SHEET,
      identityBand: "المسؤول عنه في هذا الاجتماع",
      columnsAfterName: servedScopeColumnsOf(report),
      people: servants,
    })]),
    attendanceLogSheet(report),
  ];

  return writeExcelFile(sheets.map(({ sheet }) => sheet), {
    fontFamily: "Arial",
    fontSize: 11,
    features: [
      cachedFormulaResults(sheets),
      linksToOtherSheets(sheets),
      pageScaling(sheets),
      headersRepeatedOnEachPage(sheets),
      printedPageHeaderFooter,
      rightToLeftText,
      activePaneBelowFrozenRows,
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
      textOf: ({ servedScopes }) =>
        studyYearNamesLabel(
          servedScopes.map(({ studyYear }) => studyYear),
          studyYears,
        ),
      isWrapped: true,
    },
    {
      header: "نوع المخدومين المسؤول عنهم",
      width: 15,
      textOf: ({ servedScopes }) =>
        groupGendersLabel(servedScopes.map(({ isMale }) => isMale)),
    },
  ];
}
