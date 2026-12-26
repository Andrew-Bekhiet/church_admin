import { type Row } from "write-excel-file/node";
import {
  type AttendanceReport,
  type ReportedPerson,
  type Servant,
} from "../domain/attendance_report";
import {
  groupGendersLabel,
  NO_STUDY_YEAR,
  personGenderLabel,
  studyYearNamesLabel,
} from "../domain/attendance_wording";
import {
  BODY_CELL,
  DAY_WITH_WEEKDAY_FORMAT,
  LAST_HEADER_ROW_CELL,
  MUTED_TEXT,
  TIME_FORMAT,
  WRAPPED_TEXT,
} from "./cell_styles";
import { excelSerialOfDay, excelTimeOfDay } from "./excel_date_time";
import { printedHeaderAndFooterOf } from "./printed_header_and_footer";
import { LOG_SHEET, type WorkbookSheet } from "./workbook_sheet";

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

interface LoggedPerson {
  person: ReportedPerson;
  category: "مخدوم" | "خادم";
  studyYears: string;
  gender: string;
}

export function attendanceLogSheet(report: AttendanceReport): WorkbookSheet {
  const people = [
    ...report.persons.map(loggedPerson),
    ...report.servants.map((servant) => loggedServant(servant, report)),
  ];
  const rows = report.heldDays.flatMap((day) =>
    people
      .filter(({ person: { attendanceByDay, communionDays } }) =>
        attendanceByDay.has(day) || communionDays?.has(day)
      )
      .sort((a, b) => byCategory(a, b) || byAttendanceTimeOn(day, a, b))
      .map((person) => logRow(person, day, report.meeting.name))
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
      ...printedHeaderAndFooterOf(report, LOG_SHEET),
    },
  };
}

function loggedPerson(person: ReportedPerson): LoggedPerson {
  return {
    person,
    category: "مخدوم",
    studyYears: person.studyYear?.name ?? NO_STUDY_YEAR,
    gender: personGenderLabel(person.isMale),
  };
}

function loggedServant(
  person: Servant,
  { studyYears }: AttendanceReport,
): LoggedPerson {
  return {
    person,
    category: "خادم",
    studyYears: studyYearNamesLabel(
      person.servedScopes.map(({ studyYear }) => studyYear),
      studyYears,
    ),
    gender: groupGendersLabel(person.servedScopes.map(({ isMale }) => isMale)),
  };
}

function byCategory(a: LoggedPerson, b: LoggedPerson): number {
  return Number(a.category === "خادم") - Number(b.category === "خادم");
}

function byAttendanceTimeOn(day: string, a: LoggedPerson, b: LoggedPerson): number {
  return attendanceMillisOn(day, a) - attendanceMillisOn(day, b);
}

function attendanceMillisOn(day: string, { person }: LoggedPerson): number {
  const attendance = person.attendanceByDay.get(day);

  return attendance ? Date.parse(attendance.datetime) : Number.MAX_SAFE_INTEGER;
}

function logRow(
  { person, category, studyYears, gender }: LoggedPerson,
  day: string,
  meetingName: string,
): Row {
  const attendance = person.attendanceByDay.get(day);
  const textCell = { ...BODY_CELL, ...WRAPPED_TEXT, wrap: false };

  return [
    { ...textCell, value: excelSerialOfDay(day), format: DAY_WITH_WEEKDAY_FORMAT },
    attendance
      ? {
        ...BODY_CELL,
        value: excelTimeOfDay(attendance.datetime),
        format: TIME_FORMAT,
      }
      : BODY_CELL,
    { ...textCell, value: person.name },
    { ...BODY_CELL, value: category },
    { ...textCell, value: studyYears },
    { ...BODY_CELL, value: gender },
    { ...BODY_CELL, value: attendance ? 1 : 0 },
    person.communionDays === null
      ? BODY_CELL
      : { ...BODY_CELL, value: person.communionDays.has(day) ? 1 : 0 },
    { ...textCell, value: meetingName },
    attendance?.recordedBy
      ? { ...textCell, value: attendance.recordedBy }
      : BODY_CELL,
    { ...BODY_CELL, fontSize: 9, textColor: MUTED_TEXT, value: person.personId },
  ];
}
