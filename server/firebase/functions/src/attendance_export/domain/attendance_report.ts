import {
  AttendanceExportRequest,
  chosenScopesOf,
  includesPersons,
} from "./attendance_export_request";
import {
  AttendanceRecords,
  AttendanceRow,
  ExportedMeeting,
  heldDaysIn,
  RosterRow,
  scopeOf,
  ServantAccountRow,
  StudyYear,
  VisiblePersonRow,
} from "./attendance_records";
import {
  isInAnyScope,
  overlapsAnyScope,
  PersonStudyYearAndGender,
  StudyYearGenderScope,
} from "./study_year_gender_scope";

export interface AttendanceMark {
  datetime: string;
  recordedBy: string | null;
}

export interface ReportedPerson {
  personId: string;
  name: string;
  studyYear: StudyYear | null;
  isMale: boolean | null;
  isOnRoster: boolean;
  attendanceByDay: Map<string, AttendanceMark>;
  /** Null when the caller may not see this servant's communions, which is not the same as having none. */
  communionDays: Set<string> | null;
}

export interface Servant extends ReportedPerson {
  /** The part of the meeting this servant administers; empty for a group meeting or a former servant. */
  servedScopes: StudyYearGenderScope[];
}

export interface AttendanceReport {
  meeting: ExportedMeeting;
  request: AttendanceExportRequest;
  heldDays: string[];
  studyYears: StudyYear[];
  exportableScopes: StudyYearGenderScope[];
  persons: ReportedPerson[];
  servants: Servant[];
  /** Attendance that belongs in the export, of people who were deleted or whom the caller may not see. */
  unlistedAttendanceCount: number;
}

export function attendanceReportOf({
  meeting,
  request,
  exportableScopes,
  records,
}: {
  meeting: ExportedMeeting;
  request: AttendanceExportRequest;
  exportableScopes: StudyYearGenderScope[];
  records: AttendanceRecords;
}): AttendanceReport {
  const roster = splitByRole(records.roster);
  const attendance = splitByRole(records.attendance);
  const accountByPersonId = new Map(
    records.servantAccounts.map((account) => [account.personId, account]),
  );
  const chosenScopes = chosenScopesOf(request);

  const isExported = (person: PersonStudyYearAndGender) =>
    isInAnyScope(person, exportableScopes) && isInAnyScope(person, chosenScopes);

  const persons = namedPeopleIn(
    roster.persons,
    attendance.persons,
    records,
  ).filter((person) => isExported(studyYearAndGenderOf(person)));
  const servants = namedPeopleIn(
    roster.servants,
    attendance.servants,
    records,
  ).map((servant) => ({
    ...servant,
    servedScopes: scopesServedInMeeting(
      accountByPersonId.get(servant.personId),
      meeting,
    ),
  }));
  const exportedPersonsAttendanceCount = includesPersons(request)
    ? records.dayAttendanceCounts
      .filter(({ studyYearId, gender }) =>
        isExported({ studyYear: studyYearId, isMale: gender })
      )
      .reduce((count, { personsCount }) => count + personsCount, 0)
    : 0;

  return {
    meeting,
    request,
    heldDays: heldDaysIn(records),
    studyYears: records.studyYears,
    exportableScopes,
    persons: persons.sort((a, b) =>
      byRosterMembersFirst(a, b) || byStudyYear(a, b) || byName(a, b)
    ),
    servants: servants
      .filter(({ servedScopes }) =>
        servedScopes.length === 0 ||
        servedScopes.some((scope) => overlapsAnyScope(scope, chosenScopes))
      )
      .sort((a, b) => byRosterMembersFirst(a, b) || byName(a, b)),
    unlistedAttendanceCount:
      exportedPersonsAttendanceCount - attendanceCountOf(persons) +
      attendance.servants.length - attendanceCountOf(servants),
  };
}

function splitByRole<T extends { asServant: boolean }>(
  rows: T[],
): { persons: T[]; servants: T[] } {
  const persons: T[] = [];
  const servants: T[] = [];
  for (const row of rows) (row.asServant ? servants : persons).push(row);

  return { persons, servants };
}

function attendanceCountOf(people: ReportedPerson[]): number {
  return people.reduce((count, { attendanceByDay }) => count + attendanceByDay.size, 0);
}

export type NothingToExportReason = "no-attendance-days" | "no-matching-people";

export function nothingToExportReasonIn({
  heldDays,
  persons,
  servants,
}: AttendanceReport): NothingToExportReason | null {
  if (heldDays.length === 0) return "no-attendance-days";

  return persons.length + servants.length === 0 ? "no-matching-people" : null;
}

export function attendanceCountOn(day: string, people: ReportedPerson[]): number {
  return people.filter(({ attendanceByDay }) => attendanceByDay.has(day)).length;
}

/** Null when the caller may not see the communions of any of these people. */
export function communionCountOn(
  day: string,
  people: ReportedPerson[],
): number | null {
  const visible = people.filter(({ communionDays }) => communionDays !== null);

  return visible.length === 0
    ? null
    : visible.filter(({ communionDays }) => communionDays?.has(day)).length;
}

function namedPeopleIn(
  rosterRows: RosterRow[],
  attendanceRows: AttendanceRow[],
  { visiblePersons, servantAccounts, studyYears }: AttendanceRecords,
): ReportedPerson[] {
  const rosterRowByPersonId = new Map(
    rosterRows.map((row) => [row.personId, row]),
  );
  const personById = new Map(visiblePersons.map((person) => [person.id, person]));
  const accountByPersonId = new Map(
    servantAccounts.map((account) => [account.personId, account]),
  );
  const attendanceByPersonId = attendanceRows.reduce(
    (byPersonId, { personId, day, datetime, recordedByUser }) =>
      byPersonId.set(
        personId,
        (byPersonId.get(personId) ?? new Map<string, AttendanceMark>())
          .set(day, { datetime, recordedBy: recordedByUser?.name ?? null }),
      ),
    new Map<string, Map<string, AttendanceMark>>(),
  );
  const personsIds = new Set([
    ...rosterRowByPersonId.keys(),
    ...attendanceByPersonId.keys(),
  ]);

  return [...personsIds].flatMap((personId) => {
    const rosterRow = rosterRowByPersonId.get(personId);
    const person = personById.get(personId);
    const name = rosterRow?.name ?? person?.name ??
      accountByPersonId.get(personId)?.name;
    if (name === undefined) return [];

    const studyYearId = (rosterRow ?? person)?.studyYearId ?? null;

    return [{
      personId,
      name,
      studyYear: studyYears.find(({ order }) => order === studyYearId) ?? null,
      isMale: (rosterRow ?? person)?.gender ?? null,
      isOnRoster: rosterRow !== undefined,
      attendanceByDay: attendanceByPersonId.get(personId) ?? new Map(),
      communionDays: communionDaysOf(person),
    }];
  });
}

function communionDaysOf(person: VisiblePersonRow | undefined): Set<string> | null {
  return person
    ? new Set(person.kodasHistory.map(({ dayId }) => dayId))
    : null;
}

function scopesServedInMeeting(
  account: ServantAccountRow | undefined,
  meeting: ExportedMeeting,
): StudyYearGenderScope[] {
  return (account?.adminOn ?? [])
    .map(({ serviceStudyYear, serviceGender }) => ({
      onlyStudyYear: serviceStudyYear,
      onlyIsMale: serviceGender,
    }))
    .filter((scope) => overlapsAnyScope(scope, [scopeOf(meeting)]))
    .map(({ onlyStudyYear, onlyIsMale }) => ({
      onlyStudyYear: onlyStudyYear ?? meeting.serviceStudyYear,
      onlyIsMale: onlyIsMale ?? meeting.serviceGender,
    }));
}

function studyYearAndGenderOf(
  { studyYear, isMale }: ReportedPerson,
): PersonStudyYearAndGender {
  return { studyYear: studyYear?.order ?? null, isMale };
}

function byRosterMembersFirst(a: ReportedPerson, b: ReportedPerson): number {
  return Number(b.isOnRoster) - Number(a.isOnRoster);
}

function byStudyYear(a: ReportedPerson, b: ReportedPerson): number {
  const lastPlace = Number.MAX_SAFE_INTEGER;

  return (a.studyYear?.order ?? lastPlace) - (b.studyYear?.order ?? lastPlace);
}

function byName(a: ReportedPerson, b: ReportedPerson): number {
  return a.name.localeCompare(b.name, "ar");
}
