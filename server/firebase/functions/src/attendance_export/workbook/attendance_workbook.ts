import { printedPageHeaderFooter } from "write-excel-file/features";
import writeExcelFile from "write-excel-file/node";
import {
  type AttendanceReport,
  type ReportedPerson,
  type Servant,
} from "../domain/attendance_report";
import { buildAttendanceLogSheet } from "./attendance_log_sheet";
import {
  personGenderLabel,
  servedGendersLabelOf,
  servedStudyYearsLabelOf,
  studyYearLabelOf,
} from "./attendance_wording";
import { type IdentityColumn } from "./people_columns";
import { buildPeopleSheet } from "./people_sheet";
import { buildSummarySheet } from "./summary_sheet";
import {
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
  { header: "السنة الدراسية", width: 17, textOf: studyYearLabelOf },
  { header: "النوع", width: 10, textOf: ({ isMale }) => personGenderLabel(isMale) },
];

export async function buildAttendanceWorkbook(
  report: AttendanceReport,
  exportedAt: string,
): Promise<Buffer> {
  const { persons, servants } = report;
  const sheets: WorkbookSheet[] = [
    buildSummarySheet(report, exportedAt),
    ...(persons.length === 0 ? [] : [buildPeopleSheet(report, {
      sheetName: PERSONS_SHEET,
      identityBand: "بيانات المخدوم",
      columnsAfterName: PERSON_COLUMNS,
      people: persons,
    })]),
    ...(servants.length === 0 ? [] : [buildPeopleSheet(report, {
      sheetName: SERVANTS_SHEET,
      identityBand: "المسؤول عنه في هذا الاجتماع",
      columnsAfterName: buildServedScopeColumns(report),
      people: servants,
    })]),
    buildAttendanceLogSheet(report),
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
    ],
  }).toBuffer();
}

function buildServedScopeColumns({
  meeting,
  studyYears,
}: AttendanceReport): IdentityColumn<Servant>[] {
  if (meeting.groupId !== null) return [];

  return [
    {
      header: "السنة الدراسية المسؤول عنها",
      width: 31,
      textOf: (servant) => servedStudyYearsLabelOf(servant, studyYears),
      isWrapped: true,
    },
    {
      header: "نوع المخدومين المسؤول عنهم",
      width: 15,
      textOf: servedGendersLabelOf,
    },
  ];
}
