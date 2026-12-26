import { type Attendee, type AttendanceReport } from "../domain/attendance_report";
import {
  allColumnsOf,
  attendeeColumnsOf,
  type IdentityColumn,
} from "./attendee_columns";
import { attendeeHeaderRows, attendeeLiveCounts } from "./attendee_header_rows";
import { attendeeRow } from "./attendee_row";
import { printedHeaderAndFooterOf } from "./printed_header_and_footer";
import { type WorkbookSheet } from "./workbook_sheet";

const MOST_DAYS_READABLE_ON_ONE_PAGE = 6;
const PERCENT_WHEN_SPLIT_OVER_PAGES = 80;

export function attendeeSheet<T extends Attendee>(
  report: AttendanceReport,
  { sheetName, identityBand, columnsAfterName, attendees }: {
    sheetName: string;
    identityBand: string;
    columnsAfterName: IdentityColumn<T>[];
    attendees: T[];
  },
): WorkbookSheet {
  const { heldDays, meeting } = report;
  const columns = attendeeColumnsOf(attendees, columnsAfterName, heldDays.length);
  const allColumns = allColumnsOf(columns);
  const liveCounts = attendeeLiveCounts(attendees, heldDays, columns);

  return {
    printLayout: {
      orientation: heldDays.length === 1 ? "portrait" : "landscape",
      scale: heldDays.length > MOST_DAYS_READABLE_ON_ONE_PAGE
        ? PERCENT_WHEN_SPLIT_OVER_PAGES
        : undefined,
      repeatedRowsCount: columns.headerRowsCount,
      repeatsFirstColumn: true,
    },
    liveCounts: [
      liveCounts.people,
      ...liveCounts.days.flatMap(({ attendance, communion }) =>
        communion ? [attendance, communion] : [attendance]
      ),
    ],
    sheet: {
      sheet: sheetName,
      data: [
        ...attendeeHeaderRows({
          columns,
          liveCounts,
          heldDays,
          identityBand,
          meetingName: meeting.name,
        }),
        ...attendees.map((attendee) => attendeeRow(attendee, columns, heldDays)),
      ],
      columns: allColumns.map(({ width }) => ({ width })),
      rightToLeft: true,
      showGridLines: false,
      stickyColumnsCount: 1,
      stickyRowsCount: columns.headerRowsCount,
      autoFilter: {
        from: { row: columns.headerRowsCount, column: 1 },
        to: {
          row: columns.headerRowsCount + attendees.length,
          column: allColumns.length,
        },
      },
      ...printedHeaderAndFooterOf(report, sheetName),
    },
  };
}
