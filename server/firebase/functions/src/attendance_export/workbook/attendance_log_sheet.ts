import { type CellObject, type Row } from "write-excel-file/node";
import {
  type AttendanceMark,
  type AttendanceReport,
  type ReportedPerson,
  type Servant,
} from "../domain/attendance_report";
import {
  personGenderLabel,
  servedGendersLabelOf,
  servedStudyYearsLabelOf,
  studyYearLabelOf,
} from "./attendance_wording";
import {
  BODY_CELL,
  DAY_WITH_WEEKDAY_FORMAT,
  LAST_HEADER_ROW_CELL,
  MUTED_TEXT,
  TIME_FORMAT,
  WRAPPED_TEXT,
} from "./cell_styles";
import { excelSerialOfDay, excelTimeOfDay } from "./excel_date_time";
import { type Column } from "./people_columns";
import { buildPrintedHeaderAndFooter } from "./printed_header_and_footer";
import { LOG_SHEET, type WorkbookSheet } from "./workbook_sheet";

interface LoggedPerson {
  person: ReportedPerson;
  category: "مخدوم" | "خادم";
  studyYears: string;
  gender: string;
}

interface LogRow extends LoggedPerson {
  day: string;
  attendance: AttendanceMark | undefined;
  meetingName: string;
}

interface LogColumn extends Column {
  cellOf: (row: LogRow) => CellObject;
}

const TEXT_CELL = { ...BODY_CELL, ...WRAPPED_TEXT, wrap: false } as const satisfies CellObject;

const COLUMNS: LogColumn[] = [
  {
    header: "التاريخ",
    width: 24,
    cellOf: ({ day }) => ({
      ...TEXT_CELL,
      value: excelSerialOfDay(day),
      format: DAY_WITH_WEEKDAY_FORMAT,
    }),
  },
  {
    header: "وقت الحضور",
    width: 12,
    cellOf: ({ attendance }) =>
      attendance
        ? { ...BODY_CELL, value: excelTimeOfDay(attendance.datetime), format: TIME_FORMAT }
        : BODY_CELL,
  },
  {
    header: "الاسم",
    width: 30,
    cellOf: ({ person }) => ({ ...TEXT_CELL, value: person.name }),
  },
  {
    header: "الفئة",
    width: 10,
    cellOf: ({ category }) => ({ ...BODY_CELL, value: category }),
  },
  {
    header: "السنة الدراسية",
    width: 34,
    cellOf: ({ studyYears }) => ({ ...TEXT_CELL, value: studyYears }),
  },
  {
    header: "النوع",
    width: 13,
    cellOf: ({ gender }) => ({ ...BODY_CELL, value: gender }),
  },
  {
    header: "حضور",
    width: 9,
    cellOf: ({ attendance }) => ({ ...BODY_CELL, value: attendance ? 1 : 0 }),
  },
  {
    header: "تناول",
    width: 9,
    cellOf: ({ person: { communionDays }, day }) =>
      communionDays === null
        ? BODY_CELL
        : { ...BODY_CELL, value: communionDays.has(day) ? 1 : 0 },
  },
  {
    header: "الاجتماع",
    width: 26,
    cellOf: ({ meetingName }) => ({ ...TEXT_CELL, value: meetingName }),
  },
  {
    header: "الخادم الذي سجل",
    width: 24,
    cellOf: ({ attendance }) =>
      attendance?.recordedBy ? { ...TEXT_CELL, value: attendance.recordedBy } : BODY_CELL,
  },
  {
    header: "id",
    width: 38,
    cellOf: ({ person }) => ({
      ...BODY_CELL,
      fontSize: 9,
      textColor: MUTED_TEXT,
      value: person.personId,
    }),
  },
];

export function buildAttendanceLogSheet(report: AttendanceReport): WorkbookSheet {
  const people = [
    ...report.persons.map(createLoggedPerson),
    ...report.servants.map((servant) => createLoggedServant(servant, report)),
  ];
  const rows = report.heldDays.flatMap((day) =>
    people
      .filter(({ person: { attendanceByDay, communionDays } }) =>
        attendanceByDay.has(day) || communionDays?.has(day)
      )
      .sort((a, b) => byCategory(a, b) || byAttendanceTimeOn(day, a, b))
      .map((person) => buildLogRow(person, day, report.meeting.name))
  );

  return {
    headerRowsRepeatedOnEachPage: 1,
    sheet: {
      sheet: LOG_SHEET,
      data: [
        COLUMNS.map(({ header }) => ({ ...LAST_HEADER_ROW_CELL, value: header })),
        ...rows,
      ],
      columns: COLUMNS.map(({ width }) => ({ width })),
      orientation: "landscape",
      rightToLeft: true,
      // Excel for Mac cannot scroll a right-to-left sheet with a printed header back to its first columns
      // when only rows are frozen.
      stickyColumnsCount: 1,
      stickyRowsCount: 1,
      autoFilter: {
        from: { row: 1, column: 1 },
        to: { row: rows.length + 1, column: COLUMNS.length },
      },
      ...buildPrintedHeaderAndFooter(report, LOG_SHEET),
    },
  };
}

function createLoggedPerson(person: ReportedPerson): LoggedPerson {
  return {
    person,
    category: "مخدوم",
    studyYears: studyYearLabelOf(person),
    gender: personGenderLabel(person.isMale),
  };
}

function createLoggedServant(
  person: Servant,
  { studyYears }: AttendanceReport,
): LoggedPerson {
  return {
    person,
    category: "خادم",
    studyYears: servedStudyYearsLabelOf(person, studyYears),
    gender: servedGendersLabelOf(person),
  };
}

function byCategory(a: LoggedPerson, b: LoggedPerson): number {
  return Number(a.category === "خادم") - Number(b.category === "خادم");
}

function byAttendanceTimeOn(day: string, a: LoggedPerson, b: LoggedPerson): number {
  return getAttendanceMillisOn(day, a) - getAttendanceMillisOn(day, b);
}

function getAttendanceMillisOn(day: string, { person }: LoggedPerson): number {
  const attendance = person.attendanceByDay.get(day);

  return attendance ? Date.parse(attendance.datetime) : Number.MAX_SAFE_INTEGER;
}

function buildLogRow(
  loggedPerson: LoggedPerson,
  day: string,
  meetingName: string,
): Row {
  const row: LogRow = {
    ...loggedPerson,
    day,
    attendance: loggedPerson.person.attendanceByDay.get(day),
    meetingName,
  };

  return COLUMNS.map(({ cellOf }) => cellOf(row));
}
