import { type CellObject, type Row } from "write-excel-file/node";
import {
  type Attendee,
  type AttendanceReport,
  type Servant,
} from "../domain/attendance_report";
import {
  NO_STUDY_YEAR,
  personGenderLabel,
  servedGendersLabel,
  servedStudyYearsLabel,
} from "../domain/attendance_wording";
import {
  BODY_CELL,
  DAY_WITH_WEEKDAY_FORMAT,
  LAST_HEADER_ROW_CELL,
  MUTED_TEXT,
  TEXT_ALIGNMENT,
  TIME_FORMAT,
} from "./cell_styles";
import { excelSerialOfDay, excelTimeOfDay } from "./excel_date_time";
import { printedHeaderAndFooterOf } from "./printed_header_and_footer";
import { type WorkbookSheet } from "./workbook_sheet";

const SHEET_NAME = "سجل الحضور";
const COLUMNS = [
  { header: "التاريخ", width: 24 },
  { header: "وقت الحضور", width: 12 },
  { header: "الاسم", width: 30 },
  { header: "الفئة", width: 10 },
  { header: "السنة الدراسية", width: 34 },
  { header: "النوع", width: 13 },
  { header: "حضور", width: 9 },
  { header: "تناول", width: 9 },
  { header: "الاجتماع", width: 26 },
  { header: "الخادم الذي سجل", width: 24 },
  { header: "id", width: 38 },
];

interface LoggedAttendee {
  attendee: Attendee;
  category: "مخدوم" | "خادم";
  studyYears: string;
  gender: string;
}

export function attendanceLogSheet(report: AttendanceReport): WorkbookSheet {
  const attendees = [
    ...report.persons.map(loggedPerson),
    ...report.servants.map((servant) => loggedServant(servant, report)),
  ];
  const rows = report.heldDays.flatMap((day) =>
    attendees
      .filter(({ attendee: { attendanceByDay, communionDays } }) =>
        attendanceByDay.has(day) || communionDays?.has(day)
      )
      .sort((a, b) => byCategoryThenAttendanceTimeOn(day, a, b))
      .map((attendee) => logRow(attendee, day, report.meeting.name))
  );

  return {
    printLayout: { orientation: "landscape", repeatedRowsCount: 1 },
    liveCounts: [],
    sheet: {
      sheet: SHEET_NAME,
      data: [
        COLUMNS.map(({ header }) => ({ ...LAST_HEADER_ROW_CELL, value: header })),
        ...rows,
      ],
      columns: COLUMNS.map(({ width }) => ({ width })),
      rightToLeft: true,
      stickyRowsCount: 1,
      autoFilter: {
        from: { row: 1, column: 1 },
        to: { row: rows.length + 1, column: COLUMNS.length },
      },
      ...printedHeaderAndFooterOf(report, SHEET_NAME),
    },
  };
}

function loggedPerson(attendee: Attendee): LoggedAttendee {
  return {
    attendee,
    category: "مخدوم",
    studyYears: attendee.studyYear?.name ?? NO_STUDY_YEAR,
    gender: personGenderLabel(attendee.isMale),
  };
}

function loggedServant(
  attendee: Servant,
  { studyYears }: AttendanceReport,
): LoggedAttendee {
  return {
    attendee,
    category: "خادم",
    studyYears: servedStudyYearsLabel(attendee.servedScopes, studyYears),
    gender: servedGendersLabel(attendee.servedScopes),
  };
}

function byCategoryThenAttendanceTimeOn(
  day: string,
  a: LoggedAttendee,
  b: LoggedAttendee,
): number {
  if (a.category !== b.category) return a.category === "مخدوم" ? -1 : 1;

  return attendanceMillisOn(day, a) - attendanceMillisOn(day, b);
}

function attendanceMillisOn(day: string, { attendee }: LoggedAttendee): number {
  const attendance = attendee.attendanceByDay.get(day);

  return attendance ? Date.parse(attendance.datetime) : Number.MAX_SAFE_INTEGER;
}

function logRow(
  { attendee, category, studyYears, gender }: LoggedAttendee,
  day: string,
  meetingName: string,
): Row {
  const attendance = attendee.attendanceByDay.get(day);
  const centered = (value: string | number): CellObject =>
    ({ ...BODY_CELL, value }) as CellObject;
  const text = (value: string): CellObject => ({
    ...BODY_CELL,
    ...TEXT_ALIGNMENT,
    wrap: false,
    value,
    type: String,
  });

  return [
    { ...text(""), value: excelSerialOfDay(day), type: Number, format: DAY_WITH_WEEKDAY_FORMAT },
    attendance
      ? {
        ...BODY_CELL,
        value: excelTimeOfDay(attendance.datetime),
        format: TIME_FORMAT,
      }
      : BODY_CELL,
    text(attendee.name),
    centered(category),
    text(studyYears),
    centered(gender),
    centered(attendance ? 1 : 0),
    attendee.communionDays === null
      ? BODY_CELL
      : centered(attendee.communionDays.has(day) ? 1 : 0),
    text(meetingName),
    attendance?.recordedBy ? text(attendance.recordedBy) : BODY_CELL,
    { ...BODY_CELL, fontSize: 9, textColor: MUTED_TEXT, value: attendee.personId },
  ];
}
