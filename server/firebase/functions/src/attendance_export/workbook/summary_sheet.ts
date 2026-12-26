import { type CellObject, type Row } from "write-excel-file/node";
import { type AttendanceExportRequest, includesPersons } from "../domain/attendance_export_request";
import {
  attendanceCountOn,
  type AttendanceReport,
  communionCountOn,
  type ReportedPerson,
} from "../domain/attendance_report";
import {
  ALL_STUDY_YEARS,
  COMMUNION,
  groupGenderLabel,
  NOT_RECORDED,
  NOT_VISIBLE,
  studyYearNamesLabel,
} from "../domain/attendance_wording";
import {
  BAND_CELL,
  BODY_CELL,
  DAY_AND_TIME_FORMAT,
  DAY_WITH_WEEKDAY_FORMAT,
  HIDDEN_FILL,
  LAST_HEADER_ROW_CELL,
  LINK_CELL,
  mergedCell,
  PRESENT_FILL,
  WRAPPED_TEXT,
} from "./cell_styles";
import { excelSerialOfDay, excelSerialOfInstant } from "./excel_date_time";
import { periodLabelOf } from "./printed_header_and_footer";
import {
  LOG_SHEET,
  PERSONS_SHEET,
  PORTRAIT,
  SERVANTS_SHEET,
  type WorkbookSheet,
} from "./workbook_sheet";

const COLUMNS_WIDTHS = [30, 17, 17, 17, 17];
const VALUE_COLUMNS_COUNT = COLUMNS_WIDTHS.length - 1;
const VALUE_CHARACTERS_PER_LINE = 62;
const FIRST_LINK_ROW = 2;

const AUDIENCE_LABELS: Record<AttendanceExportRequest["audience"], string> = {
  onlyPersons: PERSONS_SHEET,
  onlyServants: SERVANTS_SHEET,
  personsAndServants: `${PERSONS_SHEET} و${SERVANTS_SHEET}`,
};

interface NamedGroup {
  name: string;
  people: ReportedPerson[];
}

export function summarySheet(
  report: AttendanceReport,
  exportedAt: string,
): WorkbookSheet {
  const groups: NamedGroup[] = [
    { name: PERSONS_SHEET, people: report.persons },
    { name: SERVANTS_SHEET, people: report.servants },
  ].filter(({ people }) => people.length > 0);

  const linkedSheets = [
    ...groups.map(({ name, people }) => ({
      targetSheet: name,
      label: `عرض كشف ${name} (${people.length})`,
    })),
    { targetSheet: LOG_SHEET, label: `عرض ${LOG_SHEET}` },
  ];

  return {
    links: linkedSheets.map(({ targetSheet }, index) => ({
      targetSheet,
      range: `A${FIRST_LINK_ROW + index}:E${FIRST_LINK_ROW + index}`,
    })),
    sheet: {
      sheet: "الملخص",
      data: [
        mergedCell(headingCell(`كشف حضور ${report.meeting.name}`, 16), COLUMNS_WIDTHS.length),
        ...linkedSheets.map(({ label }) =>
          mergedCell({ ...LINK_CELL, value: label }, COLUMNS_WIDTHS.length)
        ),
        [],
        ...exportChoicesRows(report, exportedAt),
        [],
        ...dayCountsRows(report.heldDays, groups),
        [],
        [headingCell("دليل الرموز", 13)],
        ...legendRows(report),
      ],
      columns: COLUMNS_WIDTHS.map((width) => ({ width })),
      orientation: PORTRAIT,
      rightToLeft: true,
      showGridLines: false,
    },
  };
}

function headingCell(value: string, fontSize: number): CellObject {
  return {
    ...WRAPPED_TEXT,
    alignVertical: "center",
    fontSize,
    fontWeight: "bold",
    height: fontSize * 2,
    value,
  };
}

function exportChoicesRows(
  report: AttendanceReport,
  exportedAt: string,
): Row[] {
  const { meeting, request, heldDays, studyYears, exportableScopes } = report;
  const chosenStudyYears = request.studyYears.length === 0
    ? ALL_STUDY_YEARS
    : studyYearNamesLabel(request.studyYears, studyYears);
  const isLimitedByPermissions = exportableScopes.every(
    ({ studyYear, isMale }) => studyYear !== null || isMale !== null,
  );

  return [
    labelledRow("الفترة", periodLabelOf(report)),
    labelledRow("أيام الاجتماع", heldDays.length),
    labelledRow("الفئة", AUDIENCE_LABELS[request.audience]),
    labelledRow("السنوات الدراسية", chosenStudyYears),
    labelledRow("النوع", groupGenderLabel(request.isMale)),
    ...(isLimitedByPermissions && includesPersons(request)
      ? [labelledRow(
        "المخدومين المسموح لك بتصديرهم",
        exportableScopes
          .map((scope) =>
            `${studyYearNamesLabel([scope.studyYear], studyYears)} (${groupGenderLabel(scope.isMale)})`
          )
          .join("، "),
      )]
      : []),
    ...(meeting.isArchived
      ? [labelledRow("حالة الاجتماع", "مؤرشف، لذلك يضم الملف من سُجل حضورهم فقط ولا يظهر الغائبون")]
      : []),
    ...(report.unlistedAttendanceCount > 0
      ? [labelledRow(
        "سجلات حضور غير مدرجة",
        `${report.unlistedAttendanceCount} لمخدومين أو خدام حُذفت بياناتهم أو لا تسمح صلاحياتك بعرض أسمائهم`,
      )]
      : []),
    labelledRow("تاريخ التصدير", excelSerialOfInstant(exportedAt), DAY_AND_TIME_FORMAT),
  ];
}

function labelledRow(label: string, value: string | number, format?: string): Row {
  const linesCount = Math.ceil(String(value).length / VALUE_CHARACTERS_PER_LINE);

  return [
    { ...BAND_CELL, ...WRAPPED_TEXT, height: linesCount > 1 ? 36 : BAND_CELL.height, value: label },
    ...mergedCell(
      { ...BODY_CELL, ...WRAPPED_TEXT, height: undefined, value, format } as CellObject,
      VALUE_COLUMNS_COUNT,
    ),
  ];
}

function dayCountsRows(heldDays: string[], groups: NamedGroup[]): Row[] {
  const columns = groups.flatMap(({ name, people }) => [
    {
      header: `حضور ${name}`,
      counts: heldDays.map((day) => attendanceCountOn(day, people)),
    },
    {
      header: `تناول ${name}`,
      counts: heldDays.map((day) => communionCountOn(day, people)),
    },
  ]);

  return [
    ["اليوم", ...columns.map(({ header }) => header)]
      .map((value) => ({ ...LAST_HEADER_ROW_CELL, value })),
    ...heldDays.map((day, index): Row => [
      {
        ...BODY_CELL,
        ...WRAPPED_TEXT,
        value: excelSerialOfDay(day),
        format: DAY_WITH_WEEKDAY_FORMAT,
      },
      ...columns.map(({ counts }) => numberOrNotVisibleCell(BODY_CELL, counts[index])),
    ]),
    ...(heldDays.length > 1
      ? [[
        { ...BAND_CELL, ...WRAPPED_TEXT, value: "المتوسط" },
        ...columns.map(({ counts }) =>
          numberOrNotVisibleCell(BAND_CELL, averageOf(counts), "0.0")
        ),
      ]]
      : []),
  ];
}

function numberOrNotVisibleCell(
  style: typeof BODY_CELL | typeof BAND_CELL,
  value: number | null,
  format?: string,
): CellObject {
  return value === null
    ? { ...style, value: NOT_VISIBLE }
    : { ...style, value, format };
}

function averageOf(counts: (number | null)[]): number | null {
  const visibleCounts = counts.filter((count) => count !== null);

  return visibleCounts.length === 0
    ? null
    : visibleCounts.reduce((total, count) => total + count, 0) / visibleCounts.length;
}

function legendRows({ persons, servants, meeting }: AttendanceReport): Row[] {
  const people = [...persons, ...servants];
  const hasFormerRosterMember = people.some(({ isOnRoster }) => !isOnRoster);
  const hasHiddenCommunions = people.some(({ communionDays }) => communionDays === null);

  return [
    legendRow("6:05 م", "حضر، وهذا وقت تسجيل حضوره", PRESENT_FILL),
    legendRow(COMMUNION, "سُجل له تناول في هذا اليوم، حتى لو لم يحضر الاجتماع"),
    ...(meeting.isArchived
      ? []
      : [legendRow(NOT_RECORDED, "لم يُسجل له حضور أو تناول في هذا اليوم")]),
    ...(hasHiddenCommunions
      ? [legendRow("خانة رمادية تحت التناول", "لا تسمح صلاحياتك بعرض تناول هذا الخادم، ولا يدخل في الأعداد", HIDDEN_FILL)]
      : []),
    ...(hasFormerRosterMember
      ? [legendRow("خانة فارغة", "ليس في كشف الاجتماع الآن، فلا يُحسب غائبًا")]
      : []),
    legendRow("الأعداد أعلى الكشف", "تتغير مع التصفية لتعد الظاهرين فقط"),
  ];
}

function legendRow(symbol: string, meaning: string, backgroundColor?: string): Row {
  return [
    { ...BODY_CELL, fontWeight: "bold", backgroundColor, value: symbol },
    ...mergedCell(
      { ...BODY_CELL, ...WRAPPED_TEXT, value: meaning },
      VALUE_COLUMNS_COUNT,
    ),
  ];
}
