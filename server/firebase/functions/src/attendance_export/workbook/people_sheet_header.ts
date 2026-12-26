import { type CellObject, type Row } from "write-excel-file/node";
import { getCellAddress } from "write-excel-file/utility";
import {
  attendanceCountOn,
  communionCountOn,
  type ReportedPerson,
} from "../domain/attendance_report";
import { NOT_VISIBLE } from "../domain/attendance_wording";
import {
  BAND_CELL,
  DAY_FORMAT,
  FIRST_CELL_OF_DAY,
  HEADER_CELL,
  LAST_HEADER_ROW_CELL,
  mergedCell,
  WRAPPED_TEXT,
} from "./cell_styles";
import { excelSerialOfDay } from "./excel_date_time";
import { longArabicDate } from "./printed_header_and_footer";
import { type LiveCount } from "./workbook_sheet";

const COUNT_OF_VISIBLE_NUMBERS = 102;
const COUNT_OF_VISIBLE_NON_EMPTY = 103;
const COUNTS_ROW_HEIGHT = 22;
const COLUMN_HEADERS_ROW_HEIGHT = 34;

const TOTALS: Column[] = [
  { header: "أيام الحضور", width: 10 },
  { header: "نسبة الحضور", width: 10 },
  { header: "أيام التناول", width: 10 },
];
const NARROWEST_NAME = 24;
const WIDEST_NAME = 30;

export interface Column {
  header: string;
  width: number;
}

export interface IdentityColumn<T extends ReportedPerson> extends Column {
  textOf: (person: T) => string;
  isWrapped?: boolean;
}

export interface PeopleColumns<T extends ReportedPerson> {
  identity: IdentityColumn<T>[];
  totals: Column[];
  ofEachDay: Column[];
  isSingleDay: boolean;
  headerRowsCount: number;
}

export function peopleColumnsOf<T extends ReportedPerson>(
  people: T[],
  columnsAfterName: IdentityColumn<T>[],
  isSingleDay: boolean,
): PeopleColumns<T> {
  const identity = [nameColumnFitting(people), ...columnsAfterName];

  if (isSingleDay) {
    return {
      identity,
      totals: [],
      ofEachDay: [
        { header: "وقت الحضور", width: 14 },
        { header: "التناول", width: 11 },
      ],
      isSingleDay,
      headerRowsCount: 2,
    };
  }

  return {
    identity,
    totals: TOTALS,
    ofEachDay: [
      { header: "الحضور", width: 10.5 },
      { header: "التناول", width: 8.5 },
    ],
    isSingleDay,
    headerRowsCount: 3,
  };
}

function firstDayColumnIndexIn<T extends ReportedPerson>({
  identity,
  totals,
}: PeopleColumns<T>): number {
  return identity.length + totals.length;
}

export function allColumnsOf<T extends ReportedPerson>(
  { identity, totals, ofEachDay }: PeopleColumns<T>,
  daysCount: number,
): Column[] {
  return [
    ...identity,
    ...totals,
    ...Array.from({ length: daysCount }, () => ofEachDay).flat(),
  ];
}

function nameColumnFitting<T extends ReportedPerson>(people: T[]): IdentityColumn<T> {
  const longestName = Math.max(0, ...people.map(({ name }) => name.length));

  return {
    header: "الاسم",
    width: Math.min(WIDEST_NAME, Math.max(NARROWEST_NAME, longestName + 3)),
    textOf: ({ name }) => name,
    isWrapped: true,
  };
}

export interface PeopleLiveCounts {
  people: LiveCount;
  days: { attendance: LiveCount; communion: LiveCount | null }[];
}

export function peopleLiveCounts<T extends ReportedPerson>(
  people: T[],
  heldDays: string[],
  columns: PeopleColumns<T>,
): PeopleLiveCounts {
  const firstRowIndex = columns.headerRowsCount;
  const lastRowIndex = firstRowIndex + people.length - 1;
  const liveCount = (
    countFunction: number,
    columnIndex: number,
    result: number,
  ): LiveCount => ({
    formula: `SUBTOTAL(${countFunction},${getCellAddress(firstRowIndex, columnIndex)}:${
      getCellAddress(lastRowIndex, columnIndex)
    })`,
    result,
  });

  return {
    people: liveCount(COUNT_OF_VISIBLE_NON_EMPTY, 0, people.length),
    days: heldDays.map((day, index) => {
      const attendanceColumnIndex = firstDayColumnIndexIn(columns) +
        index * columns.ofEachDay.length;
      const communionCount = communionCountOn(day, people);

      return {
        attendance: liveCount(
          COUNT_OF_VISIBLE_NUMBERS,
          attendanceColumnIndex,
          attendanceCountOn(day, people),
        ),
        communion: communionCount === null
          ? null
          : liveCount(COUNT_OF_VISIBLE_NUMBERS, attendanceColumnIndex + 1, communionCount),
      };
    }),
  };
}

export function peopleHeaderRows<T extends ReportedPerson>({
  columns,
  liveCounts,
  heldDays,
  identityBand,
  meetingName,
}: {
  columns: PeopleColumns<T>;
  liveCounts: PeopleLiveCounts;
  heldDays: string[];
  identityBand: string;
  meetingName: string;
}): Row[] {
  return [
    countsRow(columns, liveCounts, heldDays),
    ...(columns.isSingleDay
      ? []
      : [mergedDaysRow(columns, heldDays, identityBand, meetingName)]),
    columnHeadersRow(columns, heldDays),
  ];
}

function countsRow<T extends ReportedPerson>(
  columns: PeopleColumns<T>,
  { people, days }: PeopleLiveCounts,
  heldDays: string[],
): Row {
  const isDayBesideCount = columns.isSingleDay && columns.identity.length === 1;
  const peopleCountFormat = isDayBesideCount
    ? `"العدد: "0" - ${longArabicDate(heldDays[0])}"`
    : "\"العدد: \"0";
  const cellsBetweenNameAndDays = Array.from(
    { length: firstDayColumnIndexIn(columns) - 1 },
    (_, index): CellObject =>
      columns.isSingleDay && index === 0
        ? { ...BAND_CELL, value: excelSerialOfDay(heldDays[0]), format: DAY_FORMAT }
        : BAND_CELL,
  );

  return [
    {
      ...BAND_CELL,
      ...WRAPPED_TEXT,
      height: COUNTS_ROW_HEIGHT,
      ...liveCountCell(people, peopleCountFormat),
    },
    ...cellsBetweenNameAndDays,
    ...days.flatMap(({ attendance, communion }): CellObject[] => [
      {
        ...BAND_CELL,
        ...FIRST_CELL_OF_DAY,
        ...liveCountCell(attendance, "0\" حاضر\""),
      },
      {
        ...BAND_CELL,
        ...(communion
          ? liveCountCell(communion, "0\" تناول\"")
          : { value: NOT_VISIBLE }),
      },
    ]),
  ];
}

function liveCountCell(
  { formula }: LiveCount,
  format: string,
): Pick<CellObject, "format"> & { value: string; type: "Formula" } {
  return { value: formula, type: "Formula", format };
}

function mergedDaysRow<T extends ReportedPerson>(
  { identity, totals, ofEachDay }: PeopleColumns<T>,
  heldDays: string[],
  identityBand: string,
  meetingName: string,
): Row {
  const columnsAfterNameCount = identity.length - 1;

  return [
    { ...HEADER_CELL, ...WRAPPED_TEXT, value: meetingName },
    ...(columnsAfterNameCount === 0
      ? []
      : mergedCell({ ...HEADER_CELL, value: identityBand }, columnsAfterNameCount)),
    ...mergedCell({ ...HEADER_CELL, value: "خلال الفترة" }, totals.length),
    ...heldDays.flatMap((day) =>
      mergedCell(
        {
          ...HEADER_CELL,
          ...FIRST_CELL_OF_DAY,
          value: excelSerialOfDay(day),
          format: DAY_FORMAT,
        },
        ofEachDay.length,
      )
    ),
  ];
}

function columnHeadersRow<T extends ReportedPerson>(
  { identity, totals, ofEachDay }: PeopleColumns<T>,
  heldDays: string[],
): Row {
  const headerCell = {
    ...LAST_HEADER_ROW_CELL,
    height: COLUMN_HEADERS_ROW_HEIGHT,
  };
  const [attendanceColumn, communionColumn] = ofEachDay;

  return [
    ...[...identity, ...totals].map(({ header }) => ({ ...headerCell, value: header })),
    ...heldDays.flatMap(() => [
      { ...headerCell, ...FIRST_CELL_OF_DAY, value: attendanceColumn.header },
      { ...headerCell, value: communionColumn.header },
    ]),
  ];
}
