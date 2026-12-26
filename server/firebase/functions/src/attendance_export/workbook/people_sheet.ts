import { type CellObject, type Row } from "write-excel-file/node";
import { type AttendanceReport, type ReportedPerson } from "../domain/attendance_report";
import { BODY_CELL, DEFAULT_ROW_HEIGHT, WRAPPED_TEXT } from "./cell_styles";
import {
  allColumnsOf,
  dayCells,
  type IdentityColumn,
  type PeopleColumns,
  peopleColumnsOf,
} from "./people_columns";
import { peopleHeaderRows, peopleLiveCounts } from "./people_sheet_header";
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
      ...liveCounts.days.flat().flatMap(({ liveCount }) => liveCount ?? []),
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
  { identity, totals, ofEachDay }: PeopleColumns<T>,
  heldDays: string[],
): Row {
  return [
    ...identityCells(person, identity),
    ...totals.map(({ cellOf }) => cellOf(person, heldDays.length)),
    ...heldDays.flatMap((day) =>
      dayCells(ofEachDay, ({ cellOf }) => cellOf(person, day))
    ),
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
