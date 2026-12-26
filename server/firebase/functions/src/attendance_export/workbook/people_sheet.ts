import { type CellObject, type Row } from "write-excel-file/node";
import { type AttendanceReport, type ReportedPerson } from "../domain/attendance_report";
import { NOT_RECORDED, NOT_VISIBLE } from "../domain/attendance_wording";
import {
  BODY_CELL,
  COMMUNION_FORMAT,
  DEFAULT_ROW_HEIGHT,
  FIRST_CELL_OF_DAY,
  HIDDEN_FILL,
  MUTED_TEXT,
  PRESENT_FILL,
  TIME_FORMAT,
  WRAPPED_TEXT,
} from "./cell_styles";
import { excelTimeOfDay } from "./excel_date_time";
import {
  allColumnsOf,
  type IdentityColumn,
  type PeopleColumns,
  peopleColumnsOf,
  peopleHeaderRows,
  peopleLiveCounts,
} from "./people_sheet_header";
import { printedHeaderAndFooterOf } from "./printed_header_and_footer";
import { PORTRAIT, type WorkbookSheet } from "./workbook_sheet";

const MOST_DAYS_READABLE_ON_ONE_PAGE = 6;
const PERCENT_WHEN_SPLIT_OVER_PAGES = 80;
const HEIGHT_PER_WRAPPED_LINE = 16;
const CELL_PADDING_IN_CHARACTERS = 2;

export function peopleSheet<T extends ReportedPerson>(
  report: AttendanceReport,
  { sheetName, identityBand, columnsAfterName, people }: {
    sheetName: string;
    identityBand: string;
    columnsAfterName: IdentityColumn<T>[];
    people: T[];
  },
): WorkbookSheet {
  const { heldDays, meeting } = report;
  const columns = peopleColumnsOf(
    people,
    columnsAfterName,
    heldDays.length === 1,
  );
  const allColumns = allColumnsOf(columns, heldDays.length);
  const liveCounts = peopleLiveCounts(people, heldDays, columns);

  return {
    headerRowsRepeatedOnEachPage: columns.headerRowsCount,
    printScale: heldDays.length > MOST_DAYS_READABLE_ON_ONE_PAGE
      ? PERCENT_WHEN_SPLIT_OVER_PAGES
      : undefined,
    liveCounts: [
      liveCounts.people,
      ...liveCounts.days.flatMap(({ attendance, communion }) =>
        communion ? [attendance, communion] : [attendance]
      ),
    ],
    sheet: {
      sheet: sheetName,
      data: [
        ...peopleHeaderRows({
          columns,
          liveCounts,
          heldDays,
          identityBand,
          meetingName: meeting.name,
        }),
        ...people.map((person) => personRow(person, columns, heldDays)),
      ],
      columns: allColumns.map(({ width }) => ({ width })),
      orientation: columns.isSingleDay ? PORTRAIT : "landscape",
      rightToLeft: true,
      showGridLines: false,
      stickyColumnsCount: 1,
      stickyRowsCount: columns.headerRowsCount,
      autoFilter: {
        from: { row: columns.headerRowsCount, column: 1 },
        to: {
          row: columns.headerRowsCount + people.length,
          column: allColumns.length,
        },
      },
      ...printedHeaderAndFooterOf(report, sheetName),
    },
  };
}

function personRow<T extends ReportedPerson>(
  person: T,
  { identity, isSingleDay }: PeopleColumns<T>,
  heldDays: string[],
): Row {
  return [
    ...identityCells(person, identity),
    ...(isSingleDay ? [] : totalsCells(person, heldDays.length)),
    ...heldDays.flatMap((day) => [
      attendanceCell(person, day),
      communionCell(person, day),
    ]),
  ];
}

function identityCells<T extends ReportedPerson>(
  person: T,
  columns: IdentityColumn<T>[],
): CellObject[] {
  const height = heightOfWrappedText(person, columns);

  return columns.map(({ isWrapped, textOf }, index): CellObject => ({
    ...BODY_CELL,
    ...(isWrapped ? WRAPPED_TEXT : {}),
    ...(index === 0 ? { fontWeight: "bold" as const } : {}),
    height,
    value: textOf(person),
    type: String,
  }));
}

function heightOfWrappedText<T extends ReportedPerson>(
  person: T,
  columns: IdentityColumn<T>[],
): number {
  const linesCount = Math.max(
    ...columns
      .filter(({ isWrapped }) => isWrapped)
      .map(({ width, textOf }) =>
        Math.ceil(textOf(person).length / (width - CELL_PADDING_IN_CHARACTERS))
      ),
  );

  return linesCount > 1
    ? linesCount * HEIGHT_PER_WRAPPED_LINE + 4
    : DEFAULT_ROW_HEIGHT;
}

function totalsCells(
  { attendanceByDay, communionDays, isOnRoster }: ReportedPerson,
  heldDaysCount: number,
): CellObject[] {
  const attendanceRate = isOnRoster
    ? { value: attendanceByDay.size / heldDaysCount, format: "0%" }
    : {};

  return [
    { ...BODY_CELL, fontWeight: "bold", value: attendanceByDay.size },
    { ...BODY_CELL, ...attendanceRate },
    communionDays
      ? { ...BODY_CELL, value: communionDays.size }
      : { ...BODY_CELL, value: NOT_VISIBLE },
  ];
}

function attendanceCell(
  { attendanceByDay, isOnRoster }: ReportedPerson,
  day: string,
): CellObject {
  const attendance = attendanceByDay.get(day);

  if (attendance) {
    return {
      ...BODY_CELL,
      ...FIRST_CELL_OF_DAY,
      backgroundColor: PRESENT_FILL,
      value: excelTimeOfDay(attendance.datetime),
      format: TIME_FORMAT,
    };
  }

  return { ...BODY_CELL, ...FIRST_CELL_OF_DAY, ...notRecordedMark(isOnRoster) };
}

function communionCell(
  { attendanceByDay, communionDays, isOnRoster }: ReportedPerson,
  day: string,
): CellObject {
  if (communionDays === null) return { ...BODY_CELL, backgroundColor: HIDDEN_FILL };

  const cell = {
    ...BODY_CELL,
    ...(attendanceByDay.has(day) ? { backgroundColor: PRESENT_FILL } : {}),
  };

  return communionDays.has(day)
    ? { ...cell, fontWeight: "bold", value: 1, format: COMMUNION_FORMAT }
    : { ...cell, ...notRecordedMark(isOnRoster) };
}

function notRecordedMark(isExpectedInMeeting: boolean) {
  return isExpectedInMeeting
    ? { textColor: MUTED_TEXT, value: NOT_RECORDED }
    : {};
}
