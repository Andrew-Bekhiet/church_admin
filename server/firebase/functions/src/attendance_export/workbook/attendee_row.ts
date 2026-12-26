import { type CellObject, type Row } from "write-excel-file/node";
import { type Attendee } from "../domain/attendance_report";
import { ABSENT, COMMUNION, NOT_VISIBLE } from "../domain/attendance_wording";
import { type AttendeeColumns, type IdentityColumn } from "./attendee_columns";
import {
  BODY_CELL,
  DEFAULT_ROW_HEIGHT,
  FIRST_CELL_OF_DAY,
  HIDDEN_FILL,
  MUTED_TEXT,
  PRESENT_FILL,
  TEXT_ALIGNMENT,
  TIME_FORMAT,
} from "./cell_styles";
import { excelTimeOfDay } from "./excel_date_time";

const HEIGHT_PER_WRAPPED_LINE = 16;
const CELL_PADDING_IN_CHARACTERS = 2;

export function attendeeRow<T extends Attendee>(
  attendee: T,
  { identity, totals }: AttendeeColumns<T>,
  heldDays: string[],
): Row {
  return [
    ...identityCells(attendee, identity),
    ...(totals.length === 0 ? [] : totalsCells(attendee, heldDays.length)),
    ...heldDays.flatMap((day) => [
      attendanceCell(attendee, day),
      communionCell(attendee, day),
    ]),
  ];
}

function identityCells<T extends Attendee>(
  attendee: T,
  columns: IdentityColumn<T>[],
): CellObject[] {
  const height = heightOfWrappedText(attendee, columns);

  return columns.map(({ isWrapped, textOf }, index): CellObject => ({
    ...BODY_CELL,
    ...(isWrapped ? TEXT_ALIGNMENT : {}),
    ...(index === 0 ? { fontWeight: "bold" as const } : {}),
    height,
    value: textOf(attendee),
    type: String,
  }));
}

function heightOfWrappedText<T extends Attendee>(
  attendee: T,
  columns: IdentityColumn<T>[],
): number {
  const linesCount = Math.max(
    ...columns
      .filter(({ isWrapped }) => isWrapped)
      .map(({ width, textOf }) =>
        Math.ceil(textOf(attendee).length / (width - CELL_PADDING_IN_CHARACTERS))
      ),
  );

  return linesCount > 1
    ? linesCount * HEIGHT_PER_WRAPPED_LINE + 4
    : DEFAULT_ROW_HEIGHT;
}

function totalsCells(
  { attendanceByDay, communionDays, isOnRoster }: Attendee,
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
  { attendanceByDay, isOnRoster }: Attendee,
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

  return {
    ...BODY_CELL,
    ...FIRST_CELL_OF_DAY,
    ...(isOnRoster ? { textColor: MUTED_TEXT, value: ABSENT } : {}),
  };
}

function communionCell(
  { attendanceByDay, communionDays }: Attendee,
  day: string,
): CellObject {
  if (communionDays === null) return { ...BODY_CELL, backgroundColor: HIDDEN_FILL };

  return {
    ...BODY_CELL,
    ...(attendanceByDay.has(day) ? { backgroundColor: PRESENT_FILL } : {}),
    ...(communionDays.has(day) ? { fontWeight: "bold", value: COMMUNION } : {}),
  };
}
