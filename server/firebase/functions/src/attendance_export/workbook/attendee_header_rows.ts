import { type CellObject, type Row } from "write-excel-file/node";
import { getCellAddress } from "write-excel-file/utility";
import { type Attendee } from "../domain/attendance_report";
import { NOT_VISIBLE } from "../domain/attendance_wording";
import { attendanceCountOn, communionCountOn } from "../domain/day_counts";
import { type AttendeeColumns, firstDayColumnIndexIn } from "./attendee_columns";
import { type LiveCount } from "./cached_formula_results";
import {
  BAND_CELL,
  DAY_FORMAT,
  FIRST_CELL_OF_DAY,
  HEADER_CELL,
  LAST_HEADER_ROW_CELL,
  mergedCell,
  TEXT_ALIGNMENT,
} from "./cell_styles";
import { excelSerialOfDay } from "./excel_date_time";

const COUNT_VISIBLE_NUMBERS = 102;
const COUNT_VISIBLE_NON_EMPTY = 103;
const COUNTS_ROW_HEIGHT = 22;
const COLUMN_HEADERS_ROW_HEIGHT = 34;

export interface AttendeeLiveCounts {
  people: LiveCount;
  days: { attendance: LiveCount; communion: LiveCount | null }[];
}

export function attendeeLiveCounts<T extends Attendee>(
  attendees: T[],
  heldDays: string[],
  columns: AttendeeColumns<T>,
): AttendeeLiveCounts {
  const firstRowIndex = columns.headerRowsCount;
  const lastRowIndex = firstRowIndex + attendees.length - 1;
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
    people: liveCount(COUNT_VISIBLE_NON_EMPTY, 0, attendees.length),
    days: heldDays.map((day, index) => {
      const attendanceColumnIndex = firstDayColumnIndexIn(columns) +
        index * columns.ofEachDay.length;
      const communionCount = communionCountOn(day, attendees);

      return {
        attendance: liveCount(
          COUNT_VISIBLE_NUMBERS,
          attendanceColumnIndex,
          attendanceCountOn(day, attendees),
        ),
        communion: communionCount === null
          ? null
          : liveCount(COUNT_VISIBLE_NON_EMPTY, attendanceColumnIndex + 1, communionCount),
      };
    }),
  };
}

export function attendeeHeaderRows<T extends Attendee>({
  columns,
  liveCounts,
  heldDays,
  identityBand,
  meetingName,
}: {
  columns: AttendeeColumns<T>;
  liveCounts: AttendeeLiveCounts;
  heldDays: string[];
  identityBand: string;
  meetingName: string;
}): Row[] {
  return [
    countsRow(columns, liveCounts, heldDays),
    ...(heldDays.length === 1
      ? []
      : [mergedDaysRow(columns, heldDays, identityBand, meetingName)]),
    columnHeadersRow(columns, heldDays),
  ];
}

function countsRow<T extends Attendee>(
  columns: AttendeeColumns<T>,
  { people, days }: AttendeeLiveCounts,
  heldDays: string[],
): Row {
  const cellsBetweenNameAndDays = Array.from(
    { length: firstDayColumnIndexIn(columns) - 1 },
    (_, index): CellObject =>
      heldDays.length === 1 && index === 0
        ? { ...BAND_CELL, value: excelSerialOfDay(heldDays[0]), format: DAY_FORMAT }
        : BAND_CELL,
  );

  return [
    {
      ...BAND_CELL,
      ...TEXT_ALIGNMENT,
      height: COUNTS_ROW_HEIGHT,
      ...liveCountCell(people, "\"العدد: \"0"),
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

function mergedDaysRow<T extends Attendee>(
  { identity, totals, ofEachDay }: AttendeeColumns<T>,
  heldDays: string[],
  identityBand: string,
  meetingName: string,
): Row {
  const columnsAfterNameCount = identity.length - 1;

  return [
    { ...HEADER_CELL, ...TEXT_ALIGNMENT, value: meetingName },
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

function columnHeadersRow<T extends Attendee>(
  { identity, totals, ofEachDay }: AttendeeColumns<T>,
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
