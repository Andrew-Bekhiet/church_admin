import { randomUUID } from "node:crypto";
import { ensureStudyYearsAndPersonTypesExist, runSql } from "./local_hasura";

export type RosterMember =
  | "boy in year 4"
  | "girl in year 4"
  | "boy in year 5"
  | "boy with no study year"
  | "group member"
  | "serving member, as a person"
  | "servant of year 5"
  | "servant of the group"
  | "serving member, as a servant";

export interface RosterEntry {
  meetingId: string;
  personId: string;
  asServant: boolean;
}

export interface SeededRoster {
  serviceId: string;
  groupId: string;
  entries: Record<RosterMember, RosterEntry>;
}

/**
 * A service meeting and a group meeting, neither narrowed to a study year or a
 * gender, with everyone on their rosters.
 */
export async function seedRoster(): Promise<SeededRoster> {
  await ensureStudyYearsAndPersonTypesExist();

  const [serviceId, groupId, serviceMeetingId, groupMeetingId] = newIds(4);
  const [boyInYear4, girlInYear4, boyInYear5, boyWithNoStudyYear, groupMember] = newIds(5);
  const [servantOfYear5, servantOfGroup, servantOfYear5Uid, servantOfGroupUid] = newIds(4);
  const [servingMember, servingMemberUid] = newIds(2);

  await runSql(
    `insert into public.services (id, name) values ('${serviceId}', 'service ${serviceId}');
     insert into public.groups (id, name, service_id)
     values ('${groupId}', 'group ${groupId}', '${serviceId}');
     insert into history.meetings (id, name, service_id, group_id) values
       ('${serviceMeetingId}', 'service meeting', '${serviceId}', null),
       ('${groupMeetingId}', 'group meeting', null, '${groupId}');
     insert into auth.users_data (uid, name) values
       ('${servantOfYear5Uid}', 'servant ${servantOfYear5Uid}'),
       ('${servantOfGroupUid}', 'servant ${servantOfGroupUid}'),
       ('${servingMemberUid}', 'serving member ${servingMemberUid}');
     insert into auth.users_admin_on (uid, admin_on_service, service_study_year, admin_on_group) values
       ('${servantOfYear5Uid}', '${serviceId}', 5, null),
       ('${servantOfGroupUid}', null, null, '${groupId}'),
       ('${servingMemberUid}', '${serviceId}', 5, null);
     insert into public.persons (id, name, gender, study_year_id, uid) values
       ('${boyInYear4}', 'boy in year 4', true, 4, null),
       ('${girlInYear4}', 'girl in year 4', false, 4, null),
       ('${boyInYear5}', 'boy in year 5', true, 5, null),
       ('${boyWithNoStudyYear}', 'boy with no study year', true, null, null),
       ('${groupMember}', 'group member', true, 4, null),
       ('${servantOfYear5}', 'servant ${servantOfYear5Uid}', true, null, '${servantOfYear5Uid}'),
       ('${servantOfGroup}', 'servant ${servantOfGroupUid}', true, null, '${servantOfGroupUid}'),
       ('${servingMember}', 'serving member ${servingMemberUid}', true, 6, '${servingMemberUid}');
     insert into public.persons_services (person_id, service_id)
     select unnest(array['${boyInYear4}', '${girlInYear4}', '${boyInYear5}',
       '${boyWithNoStudyYear}', '${groupMember}', '${servingMember}']::uuid[]), '${serviceId}';
     insert into public.persons_groups (person_id, group_id)
     values ('${groupMember}', '${groupId}');`,
  );

  return {
    serviceId,
    groupId,
    entries: {
      "boy in year 4": { meetingId: serviceMeetingId, personId: boyInYear4, asServant: false },
      "girl in year 4": { meetingId: serviceMeetingId, personId: girlInYear4, asServant: false },
      "boy in year 5": { meetingId: serviceMeetingId, personId: boyInYear5, asServant: false },
      "boy with no study year": {
        meetingId: serviceMeetingId,
        personId: boyWithNoStudyYear,
        asServant: false,
      },
      "group member": { meetingId: groupMeetingId, personId: groupMember, asServant: false },
      "serving member, as a person": {
        meetingId: serviceMeetingId,
        personId: servingMember,
        asServant: false,
      },
      "servant of year 5": {
        meetingId: serviceMeetingId,
        personId: servantOfYear5,
        asServant: true,
      },
      "servant of the group": {
        meetingId: groupMeetingId,
        personId: servantOfGroup,
        asServant: true,
      },
      "serving member, as a servant": {
        meetingId: serviceMeetingId,
        personId: servingMember,
        asServant: true,
      },
    },
  };
}

export interface RecordingScope {
  on: "service" | "group";
  studyYear?: number;
  isMale?: boolean;
  recordsPersons?: boolean;
  recordsServants?: boolean;
}

export async function seedRecorder(
  roster: SeededRoster,
  scopes: RecordingScope[],
  permissions: string[],
): Promise<string> {
  const uid = randomUUID();

  await runSql(
    [
      `insert into auth.users_data (uid, name) values ('${uid}', 'recorder ${uid}');`,
      ...permissions.map((permission) =>
        `insert into auth.users_permissions (uid, permission) values ('${uid}', '${permission}');`),
      ...scopes.map((scope) => adminOnInsertFor(uid, roster, scope)),
    ].join("\n"),
  );

  return uid;
}

function adminOnInsertFor(uid: string, roster: SeededRoster, scope: RecordingScope): string {
  const recordsPersons = scope.recordsPersons ?? false;
  const recordsServants = scope.recordsServants ?? false;

  if (scope.on === "group") {
    return `insert into auth.users_admin_on
       (uid, admin_on_group, service_study_year, service_gender,
        group_allow_record_attendance, group_allow_record_servants_attendance)
     values ('${uid}', '${roster.groupId}', ${scope.studyYear ?? null}, ${scope.isMale ?? null},
       ${recordsPersons}, ${recordsServants});`;
  }

  return `insert into auth.users_admin_on
       (uid, admin_on_service, service_study_year, service_gender,
        service_allow_record_attendance, service_allow_record_servants_attendance)
     values ('${uid}', '${roster.serviceId}', ${scope.studyYear ?? null}, ${scope.isMale ?? null},
       ${recordsPersons}, ${recordsServants});`;
}

export async function seedAttendanceOfEveryone(
  roster: SeededRoster,
  at: string,
): Promise<Record<RosterMember, string>> {
  const [recordedBy] = newIds(1);
  const seeded = labelledEntriesOf(roster).map(([member, entry]) => ({
    member,
    entry,
    attendanceId: randomUUID(),
  }));

  await runSql(
    `insert into auth.users_data (uid, name) values ('${recordedBy}', 'recorder ${recordedBy}');
     insert into history.attendance_history
       (id, meeting_id, person_id, as_servant, datetime, recorded_by)
     values ${seeded.map(({ entry, attendanceId }) =>
      `('${attendanceId}', '${entry.meetingId}', '${entry.personId}', ${entry.asServant},
        '${at}', '${recordedBy}')`).join(", ")};`,
  );

  return Object.fromEntries(
    seeded.map(({ member, attendanceId }) => [member, attendanceId]),
  ) as Record<RosterMember, string>;
}

/** The stored attendance time of everyone on the roster who has one. */
export async function attendanceTimesOf(
  roster: SeededRoster,
): Promise<Partial<Record<RosterMember, string>>> {
  const rows = await runSql(
    `select person_id, as_servant, to_char(datetime at time zone 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"')
     from history.attendance_history
     where meeting_id in (
       select id from history.meetings
       where service_id = '${roster.serviceId}' or group_id = '${roster.groupId}'
     );`,
  );

  return Object.fromEntries(
    rows.map(([personId, asServant, time]) => {
      const stored = labelledEntriesOf(roster).find(([, entry]) =>
        entry.personId === personId && entry.asServant === (asServant === "t"));

      return [stored![0], time];
    }),
  );
}

export function labelledEntriesOf(roster: SeededRoster): [RosterMember, RosterEntry][] {
  return Object.entries(roster.entries) as [RosterMember, RosterEntry][];
}

function newIds(count: number): string[] {
  return Array.from({ length: count }, () => randomUUID());
}
