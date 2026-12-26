import { type CellObject, type Row } from "write-excel-file/node";
import { includesPersons } from "../domain/attendance_export_request";
import {
  type Attendee,
  type AttendanceReport,
} from "../domain/attendance_report";
import {
  ABSENT,
  ALL_STUDY_YEARS,
  COMMUNION,
  NOT_VISIBLE,
  servedGenderLabel,
  servedStudyYearsLabel,
} from "../domain/attendance_wording";
import { attendanceCountOn, communionCountOn } from "../domain/day_counts";
import {
  BAND_CELL,
  BODY_CELL,
  DAY_AND_TIME_FORMAT,
  DAY_WITH_WEEKDAY_FORMAT,
  HIDDEN_FILL,
  LAST_HEADER_ROW_CELL,
  mergedCell,
  PRESENT_FILL,
  TEXT_ALIGNMENT,
} from "./cell_styles";
import { excelSerialOfDay, excelSerialOfInstant } from "./excel_date_time";
import { periodLabelOf } from "./printed_header_and_footer";
import { type WorkbookSheet } from "./workbook_sheet";

const COLUMNS_WIDTHS = [30, 17, 17, 17, 17];
const VALUE_COLUMNS_COUNT = COLUMNS_WIDTHS.length - 1;
const VALUE_CHARACTERS_PER_LINE = 62;

interface Audience {
  name: string;
  attendees: Attendee[];
}

export function summarySheet(
  report: AttendanceReport,
  exportedAt: string,
): WorkbookSheet {
  const audiences: Audience[] = [
    { name: "المخدومين", attendees: report.persons },
    { name: "الخدام", attendees: report.servants },
  ].filter(({ attendees }) => attendees.length > 0);

  return {
    printLayout: { orientation: "portrait" },
    liveCounts: [],
    sheet: {
      sheet: "الملخص",
      data: [
        mergedCell(headingCell(`كشف حضور ${report.meeting.name}`, 16), COLUMNS_WIDTHS.length),
        ...exportScopeRows(report, audiences, exportedAt),
        [],
        ...dayCountsRows(report.heldDays, audiences),
        [],
        [headingCell("دليل الرموز", 13)],
        ...legendRows(report),
      ],
      columns: COLUMNS_WIDTHS.map((width) => ({ width })),
      rightToLeft: true,
      showGridLines: false,
    },
  };
}

function headingCell(value: string, fontSize: number): CellObject {
  return {
    ...TEXT_ALIGNMENT,
    alignVertical: "center",
    fontSize,
    fontWeight: "bold",
    height: fontSize * 2,
    value,
  };
}

function exportScopeRows(
  report: AttendanceReport,
  audiences: Audience[],
  exportedAt: string,
): Row[] {
  const { meeting, request, heldDays, studyYears, exportableScopes } = report;
  const chosenStudyYears = request.studyYears.length === 0
    ? ALL_STUDY_YEARS
    : servedStudyYearsLabel(
      request.studyYears.map((studyYear) => ({ studyYear, isMale: null })),
      studyYears,
    );
  const isLimitedByPermissions = exportableScopes.every(
    ({ studyYear, isMale }) => studyYear !== null || isMale !== null,
  );

  return [
    labelledRow("الفترة", periodLabelOf(report)),
    labelledRow("أيام الاجتماع", heldDays.length),
    labelledRow("الفئة", audiences.map(({ name }) => name).join(" و")),
    labelledRow("السنوات الدراسية", chosenStudyYears),
    labelledRow("النوع", servedGenderLabel(request.isMale)),
    ...(isLimitedByPermissions && includesPersons(request)
      ? [labelledRow(
        "المخدومين المسموح لك بتصديرهم",
        exportableScopes
          .map((scope) =>
            `${servedStudyYearsLabel([scope], studyYears)} (${servedGenderLabel(scope.isMale)})`
          )
          .join("، "),
      )]
      : []),
    ...(meeting.isArchived
      ? [labelledRow("حالة الاجتماع", "مؤرشف، لذلك يضم الملف من سُجل حضورهم فقط ولا يظهر الغائبون")]
      : []),
    ...(report.unnamedAttendanceCount > 0
      ? [labelledRow(
        "سجلات حضور غير مدرجة",
        `${report.unnamedAttendanceCount} لمخدومين أو خدام حُذفت بياناتهم أو لا تسمح صلاحياتك بعرض أسمائهم`,
      )]
      : []),
    labelledRow("تاريخ التصدير", excelSerialOfInstant(exportedAt), DAY_AND_TIME_FORMAT),
  ];
}

function labelledRow(label: string, value: string | number, format?: string): Row {
  const linesCount = Math.ceil(String(value).length / VALUE_CHARACTERS_PER_LINE);

  return [
    { ...BAND_CELL, ...TEXT_ALIGNMENT, height: linesCount > 1 ? 36 : BAND_CELL.height, value: label },
    ...mergedCell(
      { ...BODY_CELL, ...TEXT_ALIGNMENT, height: undefined, value, format } as CellObject,
      VALUE_COLUMNS_COUNT,
    ),
  ];
}

function dayCountsRows(heldDays: string[], audiences: Audience[]): Row[] {
  const columns = audiences.flatMap(({ name, attendees }) => [
    {
      header: `حضور ${name}`,
      counts: heldDays.map((day) => attendanceCountOn(day, attendees)),
    },
    {
      header: `تناول ${name}`,
      counts: heldDays.map((day) => communionCountOn(day, attendees)),
    },
  ]);

  return [
    ["اليوم", ...columns.map(({ header }) => header)]
      .map((value) => ({ ...LAST_HEADER_ROW_CELL, value })),
    ...heldDays.map((day, index): Row => [
      {
        ...BODY_CELL,
        ...TEXT_ALIGNMENT,
        value: excelSerialOfDay(day),
        format: DAY_WITH_WEEKDAY_FORMAT,
      },
      ...columns.map(({ counts }) => numberOrNotVisibleCell(BODY_CELL, counts[index])),
    ]),
    ...(heldDays.length > 1
      ? [[
        { ...BAND_CELL, ...TEXT_ALIGNMENT, value: "المتوسط" },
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
  const attendees = [...persons, ...servants];
  const hasFormerRosterMember = attendees.some(({ isOnRoster }) => !isOnRoster);
  const hasHiddenCommunions = attendees.some(({ communionDays }) => communionDays === null);
  const absentRow = meeting.isArchived
    ? []
    : [legendRow(ABSENT, "غائب: في كشف الاجتماع الآن ولم يُسجل حضوره في هذا اليوم")];

  return [
    legendRow("6:05 م", "حضر، وهذا وقت تسجيل حضوره", PRESENT_FILL),
    ...absentRow,
    legendRow(COMMUNION, "سُجل له تناول في هذا اليوم، حتى لو لم يحضر الاجتماع"),
    legendRow("خانة فارغة تحت التناول", "لم يُسجل له تناول في هذا اليوم"),
    ...(hasHiddenCommunions
      ? [legendRow("خانة رمادية تحت التناول", "لا تسمح صلاحياتك بعرض تناول هذا الخادم، ولا يدخل في الأعداد", HIDDEN_FILL)]
      : []),
    ...(hasFormerRosterMember
      ? [legendRow("خانة فارغة تحت الحضور", "حضر في الفترة لكنه ليس في كشف الاجتماع الآن، فلا يُحسب غائبًا")]
      : []),
    legendRow("الأعداد أعلى الكشف", "تتغير مع التصفية لتعد الظاهرين فقط"),
  ];
}

function legendRow(symbol: string, meaning: string, backgroundColor?: string): Row {
  return [
    { ...BODY_CELL, fontWeight: "bold", backgroundColor, value: symbol },
    ...mergedCell(
      { ...BODY_CELL, ...TEXT_ALIGNMENT, value: meaning },
      VALUE_COLUMNS_COUNT,
    ),
  ];
}
