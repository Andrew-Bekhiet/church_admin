import { type CellObject, type Row } from "write-excel-file/node";
import { getCellAddress } from "write-excel-file/utility";
import { type ReportedPerson } from "../domain/attendance_report";
import { longArabicDate, NOT_VISIBLE } from "./attendance_wording";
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
import { dayCells, type PeopleColumns } from "./people_columns";
import { type LiveCount } from "./workbook_sheet";

const COUNT_OF_VISIBLE_NUMBERS = 102;
const COUNT_OF_VISIBLE_NON_EMPTY = 103;
const COUNTS_ROW_HEIGHT = 22;
const COLUMN_HEADERS_ROW_HEIGHT = 34;

interface DayColumnLiveCount {
  format: string;
  /** Null when the caller may not see it for any of these people. */
  liveCount: LiveCount | null;
}

export interface PeopleLiveCounts {
  people: LiveCount;
  days: DayColumnLiveCount[][];
}

export function buildPeopleLiveCounts<T extends ReportedPerson>(
  people: T[],
  heldDays: string[],
  columns: PeopleColumns<T>,
): PeopleLiveCounts {
  const firstRowIndex = columns.headerRowsCount;
  const lastRowIndex = firstRowIndex + people.length - 1;
  const createLiveCount = (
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
    people: createLiveCount(COUNT_OF_VISIBLE_NON_EMPTY, 0, people.length),
    days: heldDays.map((day, dayIndex) =>
      columns.ofEachDay.map(({ countOn, countFormat }, columnIndex) => {
        const count = countOn(day, people);

        return {
          format: countFormat,
          liveCount: count === null ? null : createLiveCount(
            COUNT_OF_VISIBLE_NUMBERS,
            getFirstDayColumnIndex(columns) + dayIndex * columns.ofEachDay.length + columnIndex,
            count,
          ),
        };
      })
    ),
  };
}

function getFirstDayColumnIndex<T extends ReportedPerson>({
  identity,
  totals,
}: PeopleColumns<T>): number {
  return identity.length + totals.length;
}

export function buildPeopleHeaderRows<T extends ReportedPerson>({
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
    buildCountsRow(columns, liveCounts, heldDays),
    ...(columns.isSingleDay
      ? []
      : [buildMergedDaysRow(columns, heldDays, identityBand, meetingName)]),
    buildColumnHeadersRow(columns, heldDays),
  ];
}

function buildCountsRow<T extends ReportedPerson>(
  columns: PeopleColumns<T>,
  { people, days }: PeopleLiveCounts,
  heldDays: string[],
): Row {
  const isDayBesideCount = columns.isSingleDay && columns.identity.length === 1;
  const peopleCountFormat = isDayBesideCount
    ? `"العدد: "0" - ${longArabicDate(heldDays[0])}"`
    : "\"العدد: \"0";
  const cellsBetweenNameAndDays = Array.from(
    { length: getFirstDayColumnIndex(columns) - 1 },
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
      ...buildLiveCountCell(people, peopleCountFormat),
    },
    ...cellsBetweenNameAndDays,
    ...days.flatMap((columnsOfDay) =>
      dayCells(columnsOfDay, ({ liveCount, format }) => ({
        ...BAND_CELL,
        ...(liveCount ? buildLiveCountCell(liveCount, format) : { value: NOT_VISIBLE }),
      }))
    ),
  ];
}

function buildLiveCountCell(
  { formula }: LiveCount,
  format: string,
): Pick<CellObject, "format"> & { value: string; type: "Formula" } {
  return { value: formula, type: "Formula", format };
}

function buildMergedDaysRow<T extends ReportedPerson>(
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

function buildColumnHeadersRow<T extends ReportedPerson>(
  { identity, totals, ofEachDay }: PeopleColumns<T>,
  heldDays: string[],
): Row {
  const headerCell = {
    ...LAST_HEADER_ROW_CELL,
    height: COLUMN_HEADERS_ROW_HEIGHT,
  };

  return [
    ...[...identity, ...totals].map(({ header }) => ({ ...headerCell, value: header })),
    ...heldDays.flatMap(() =>
      dayCells(ofEachDay, ({ header }) => ({ ...headerCell, value: header }))
    ),
  ];
}
