import { type CellObject } from "write-excel-file/node";
import {
  attendanceCountOn,
  communionCountOn,
  type ReportedPerson,
} from "../domain/attendance_report";
import { NOT_RECORDED, NOT_VISIBLE } from "./attendance_wording";
import {
  BODY_CELL,
  COMMUNION_FORMAT,
  FIRST_CELL_OF_DAY,
  HIDDEN_FILL,
  MUTED_TEXT,
  PRESENT_FILL,
  TIME_FORMAT,
} from "./cell_styles";
import { excelTimeOfDay } from "./excel_date_time";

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

interface TotalColumn extends Column {
  cellOf: (person: ReportedPerson, heldDaysCount: number) => CellObject;
}

export interface DayColumn extends Column {
  cellOf: (person: ReportedPerson, day: string) => CellObject;
  /** Null when the caller may not see it for any of these people. */
  countOn: (day: string, people: ReportedPerson[]) => number | null;
  countFormat: string;
}

export interface PeopleColumns<T extends ReportedPerson> {
  identity: IdentityColumn<T>[];
  totals: TotalColumn[];
  ofEachDay: DayColumn[];
  isSingleDay: boolean;
  headerRowsCount: number;
}

const TOTALS: TotalColumn[] = [
  {
    header: "أيام الحضور",
    width: 10,
    cellOf: ({ attendanceByDay }) => ({
      ...BODY_CELL,
      fontWeight: "bold",
      value: attendanceByDay.size,
    }),
  },
  { header: "نسبة الحضور", width: 10, cellOf: attendanceRateCell },
  {
    header: "أيام التناول",
    width: 10,
    cellOf: ({ communionDays }) => ({
      ...BODY_CELL,
      value: communionDays?.size ?? NOT_VISIBLE,
    }),
  },
];

const ATTENDANCE_OF_DAY = {
  cellOf: attendanceCell,
  countOn: attendanceCountOn,
  countFormat: "0\" حاضر\"",
};
const COMMUNION_OF_DAY = {
  cellOf: communionCell,
  countOn: communionCountOn,
  countFormat: "0\" تناول\"",
};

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
        { ...ATTENDANCE_OF_DAY, header: "وقت الحضور", width: 14 },
        { ...COMMUNION_OF_DAY, header: "التناول", width: 11 },
      ],
      isSingleDay,
      headerRowsCount: 2,
    };
  }

  return {
    identity,
    totals: TOTALS,
    ofEachDay: [
      { ...ATTENDANCE_OF_DAY, header: "الحضور", width: 10.5 },
      { ...COMMUNION_OF_DAY, header: "التناول", width: 8.5 },
    ],
    isSingleDay,
    headerRowsCount: 3,
  };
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

/** The cells of one day, with the line that separates it from the day before. */
export function dayCells<T>(
  items: T[],
  cellOf: (item: T) => CellObject,
): CellObject[] {
  return items.map((item, index): CellObject =>
    index === 0 ? { ...cellOf(item), ...FIRST_CELL_OF_DAY } : cellOf(item)
  );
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

function attendanceRateCell(
  { attendanceByDay, isOnRoster }: ReportedPerson,
  heldDaysCount: number,
): CellObject {
  return isOnRoster
    ? { ...BODY_CELL, value: attendanceByDay.size / heldDaysCount, format: "0%" }
    : BODY_CELL;
}

function attendanceCell(
  { attendanceByDay, isOnRoster }: ReportedPerson,
  day: string,
): CellObject {
  const attendance = attendanceByDay.get(day);

  if (attendance) {
    return {
      ...BODY_CELL,
      backgroundColor: PRESENT_FILL,
      value: excelTimeOfDay(attendance.datetime),
      format: TIME_FORMAT,
    };
  }

  return { ...BODY_CELL, ...notRecordedMark(isOnRoster) };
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
