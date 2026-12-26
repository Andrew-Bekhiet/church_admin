import { randomUUID } from "node:crypto";
import axios from "axios";
import { PushTarget, PushTargetKind } from "../../src/push/push_target";

process.env.HASURA_SERVER ??= "http://localhost:8080/v1/graphql";

function adminHeaders() {
  const adminSecret = process.env.HASURA_ADMIN_SECRET;

  if (!adminSecret) {
    throw new Error(
      "Set HASURA_ADMIN_SECRET to the local Hasura admin secret to run these tests",
    );
  }

  return { "x-hasura-admin-secret": adminSecret };
}

export async function runSql(sql: string): Promise<string[][]> {
  const response = await axios.post(
    new URL("/v2/query", process.env.HASURA_SERVER).toString(),
    { type: "run_sql", args: { source: "default", sql } },
    { headers: adminHeaders() },
  );

  return (response.data.result as string[][] | undefined)?.slice(1) ?? [];
}

export async function graphqlAs(
  role: string,
  query: string,
  variables?: Record<string, unknown>,
  userId?: string,
): Promise<{ data?: Record<string, unknown>; errors?: { message: string }[] }> {
  const response = await axios.post(
    process.env.HASURA_SERVER!,
    { query, variables },
    {
      headers: {
        ...adminHeaders(),
        "x-hasura-role": role,
        ...(userId ? { "x-hasura-user-id": userId } : {}),
      },
    },
  );

  return response.data;
}

export interface ScheduleFixture {
  isoWeekday: number;
  attendance: [string, string];
  communion?: [string, string];
  recordsServants?: boolean;
  isArchived?: boolean;
}

export interface SeededMeeting {
  meetingId: string;
  serviceId: string;
}

export async function seedService(): Promise<string> {
  const serviceId = randomUUID();

  await runSql(
    `insert into public.services (id, name) values ('${serviceId}', 'service ${serviceId}');`,
  );

  return serviceId;
}

export interface PartOfService {
  studyYear?: number;
  isMale?: boolean;
}

export async function seedMeetingWithoutSchedule(
  serviceId: string,
  heldFor: PartOfService = {},
): Promise<string> {
  const meetingId = randomUUID();

  await runSql(
    `insert into history.meetings (id, name, service_id, service_study_year, service_gender)
     values ('${meetingId}', 'meeting ${meetingId}', '${serviceId}',
       ${heldFor.studyYear ?? "null"}, ${heldFor.isMale ?? "null"});`,
  );

  return meetingId;
}

export async function seedMeetingOfGroup(groupId: string): Promise<string> {
  const meetingId = randomUUID();

  await runSql(
    `insert into history.meetings (id, name, group_id)
     values ('${meetingId}', 'meeting ${meetingId}', '${groupId}');`,
  );

  return meetingId;
}

export async function seedScheduledMeeting(
  schedule: ScheduleFixture,
  inServiceId?: string,
): Promise<SeededMeeting> {
  const serviceId = inServiceId ?? await seedService();
  const meetingId = await seedMeetingWithoutSchedule(serviceId);
  const [communionStart, communionEnd] = schedule.communion ?? [null, null];
  const timeOrNull = (time: string | null) => time === null ? "null" : `'${time}'`;

  await runSql(
    `update history.meetings set
       auto_attendance_weekday = ${schedule.isoWeekday},
       auto_attendance_start_time = '${schedule.attendance[0]}',
       auto_attendance_end_time = '${schedule.attendance[1]}',
       auto_communion_start_time = ${timeOrNull(communionStart)},
       auto_communion_end_time = ${timeOrNull(communionEnd)},
       auto_attendance_records_servants = ${schedule.recordsServants ?? false},
       is_archived = ${schedule.isArchived ?? false}
     where id = '${meetingId}';`,
  );

  return { meetingId, serviceId };
}

export async function seedHumanUser(): Promise<string> {
  const uid = randomUUID();

  await runSql(
    `insert into auth.users_data (uid, name, email, auth_id)
     values ('${uid}', 'user ${uid}', '${uid}@test.local', 'auth-${uid}');
     insert into auth.users_permissions (uid, permission) values ('${uid}', 'approved');`,
  );

  return uid;
}

export async function linkNewEmployeeCode(personId: string): Promise<string> {
  const employeeCode = `code-${randomUUID()}`;
  const addedBy = await seedHumanUser();

  await runSql(
    `insert into public.persons_fingerprint_ids (person_id, employee_code, added_by)
     values ('${personId}', '${employeeCode}', '${addedBy}');`,
  );

  return employeeCode;
}

export interface SeededPerson {
  personId: string;
  employeeCode: string;
}

export async function seedMemberWithEmployeeCode(serviceId: string): Promise<SeededPerson> {
  const personId = randomUUID();

  await runSql(
    `insert into public.persons (id, name) values ('${personId}', 'person ${personId}');
     insert into public.persons_services (person_id, service_id)
     values ('${personId}', '${serviceId}');`,
  );

  return { personId, employeeCode: await linkNewEmployeeCode(personId) };
}

async function linkNewUserTo(personId: string): Promise<string> {
  const uid = await seedHumanUser();

  await runSql(
    `update public.persons set uid = '${uid}' where id = '${personId}';`,
  );

  return uid;
}

export async function makeServantOf(
  serviceId: string,
  personId: string,
  servedParts: PartOfService[] = [{}],
): Promise<string> {
  const uid = await linkNewUserTo(personId);
  const scopes = servedParts.map(({ studyYear, isMale }) =>
    `('${uid}', '${serviceId}', ${studyYear ?? "null"}, ${isMale ?? "null"})`
  );

  await runSql(
    `insert into auth.users_admin_on (uid, admin_on_service, service_study_year, service_gender)
     values ${scopes.join(", ")};`,
  );

  return uid;
}

export async function makeServantOfGroup(
  groupId: string,
  personId: string,
): Promise<string> {
  const uid = await linkNewUserTo(personId);

  await runSql(
    `insert into auth.users_admin_on (uid, admin_on_group) values ('${uid}', '${groupId}');`,
  );

  return uid;
}

export async function removeEveryScopeOf(uid: string): Promise<void> {
  await runSql(`delete from auth.users_admin_on where uid = '${uid}';`);
}

export async function seedServantOnlyOn(
  serviceId: string,
  servedParts?: PartOfService[],
): Promise<SeededPerson> {
  const otherServiceId = await seedService();
  const servant = await seedMemberWithEmployeeCode(otherServiceId);

  await makeServantOf(serviceId, servant.personId, servedParts);

  return servant;
}

export async function softDeletePerson(personId: string): Promise<void> {
  await runSql(
    `update public.persons set deleted_at = now() where id = '${personId}';`,
  );
}

export async function recordAttendanceByHand(record: {
  meetingId: string;
  personId: string;
  asServant?: boolean;
  at: string;
  recordedBy: string;
}): Promise<void> {
  await runSql(
    `insert into history.attendance_history (meeting_id, person_id, as_servant, datetime, recorded_by)
     values ('${record.meetingId}', '${record.personId}', ${record.asServant ?? false}, '${record.at}', '${record.recordedBy}');`,
  );
}

export interface StoredAttendance {
  meetingId: string;
  asServant: boolean;
  at: string;
  recordedBy: string;
}

export async function attendanceOf(
  personId: string,
): Promise<StoredAttendance[]> {
  const rows = await runSql(
    `select meeting_id, as_servant, to_char(datetime at time zone 'utc', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'), recorded_by
     from history.attendance_history where person_id = '${personId}'
     order by meeting_id, as_servant;`,
  );

  return rows.map(([meetingId, asServant, at, recordedBy]) => ({
    meetingId,
    asServant: asServant === "t",
    at,
    recordedBy,
  }));
}

export async function communionDaysOf(personId: string): Promise<string[]> {
  const rows = await runSql(
    `select day_id::text from history.kodas_history
     where person_id = '${personId}' order by day_id;`,
  );

  return rows.map(([day]) => day);
}

export async function fingerprintBotUid(): Promise<string> {
  const [[uid]] = await runSql(
    "select uid from auth.users_data where user_type = 'fingerprint_bot';",
  );

  return uid;
}

export async function lastSyncedAt(): Promise<string | undefined> {
  const rows = await runSql(
    `select to_char(last_synced_at at time zone 'utc', 'YYYY-MM-DD"T"HH24:MI:SS"Z"')
     from operations.fingerprint_sync_status;`,
  );

  return rows[0]?.[0];
}

export async function resetLastSyncedAt(): Promise<void> {
  await runSql("delete from operations.fingerprint_sync_status;");
}

export async function seedPermission(): Promise<string> {
  const permission = `permission-${randomUUID()}`;

  await runSql(`insert into auth.permissions (name) values ('${permission}');`);

  return permission;
}

export async function seedHumanUserHolding(permission: string): Promise<string> {
  const uid = await seedHumanUser();

  await runSql(
    `insert into auth.users_permissions (uid, permission) values ('${uid}', '${permission}');`,
  );

  return uid;
}

export function newPushToken(): string {
  return `token-${randomUUID()}`;
}

export async function seedPushTarget(
  uid: string,
  target: PushTarget,
): Promise<void> {
  await runSql(
    `insert into public.users_fcm_tokens (uid, token, kind)
     values ('${uid}', '${target.token}', '${target.kind}');`,
  );
}

export async function pushTargetsOf(uid: string): Promise<PushTarget[]> {
  const rows = await runSql(
    `select kind, token from public.users_fcm_tokens
     where uid = '${uid}';`,
  );

  return sortedByKindThenToken(
    rows.map(([kind, token]) => ({ kind: kind as PushTargetKind, token })),
  );
}

export async function seedScreenCaptureAttempt(
  uid: string,
  captureKind: string,
  recordedAt: string,
): Promise<number> {
  const [[id]] = await runSql(
    `insert into operations.screen_capture_attempts (uid, capture_kind, recorded_at)
     values ('${uid}', '${captureKind}', '${recordedAt}')
     returning id;`,
  );

  return Number(id);
}

export function sortedByKindThenToken(targets: PushTarget[]): PushTarget[] {
  return [...targets].sort(
    (a, b) => a.kind.localeCompare(b.kind) || a.token.localeCompare(b.token),
  );
}

export async function ownersOfInstallationId(installationId: string): Promise<string[]> {
  const rows = await runSql(
    `select uid from public.users_fcm_tokens
     where kind = 'installation_id' and token = '${installationId}' order by uid;`,
  );

  return rows.map(([uid]) => uid);
}

export function sqlText(value: string): string {
  return `'${value.replace(/'/g, "''")}'`;
}

export async function ensureStudyYearsAndPersonTypesExist(): Promise<void> {
  await runSql(
    `insert into public.study_years (name, "order") values
       ('KG 1', -1), ('KG 2', 0), ('رابعة ابتدائي', 4), ('خامسة ابتدائي', 5), ('سادسة ابتدائي', 6)
     on conflict do nothing;
     insert into public.person_types (name, "order", is_family_admin, is_hidden) values
       ('أب', 1, true, false), ('أم', 2, true, false), ('ابن', 3, false, false)
     on conflict do nothing;`,
  );
}

export async function seedFamily(): Promise<string> {
  const familyId = randomUUID();

  await runSql(
    `insert into public.families (id, name) values ('${familyId}', 'family ${familyId}');`,
  );

  return familyId;
}

export interface PersonFixture {
  name?: string;
  gender?: boolean;
  birthdate?: string | null;
  studyYear?: number | null;
  familyId?: string | null;
  personTypeName?: string | null;
}

function sqlTextOrNull(value: string | null | undefined): string {
  return value === null || value === undefined ? "null" : sqlText(value);
}

export async function seedPerson(fixture: PersonFixture = {}): Promise<string> {
  const personId = randomUUID();
  const personTypeId = fixture.personTypeName
    ? `(select id from public.person_types where name = ${sqlText(fixture.personTypeName)})`
    : "null";

  await runSql(
    `insert into public.persons (id, name, gender, birthdate, study_year_id, family_id, person_type_id)
     values ('${personId}', ${sqlText(fixture.name ?? `person ${personId}`)}, ${fixture.gender ?? true},
       ${sqlTextOrNull(fixture.birthdate)}, ${fixture.studyYear ?? "null"},
       ${sqlTextOrNull(fixture.familyId)}, ${personTypeId});`,
  );

  return personId;
}

export async function seedOwnContact(
  personId: string,
  phone: string,
  isMainPhone = false,
): Promise<string> {
  const [[contactId]] = await runSql(
    `insert into public.contacts (person_id, phone, is_main_phone)
     values ('${personId}', '${phone}', ${isMainPhone}) returning id;`,
  );

  return contactId;
}

export async function seedFamilyContact(
  familyId: string,
  personTypeName: string,
  phone: string,
): Promise<string> {
  const [[contactId]] = await runSql(
    `insert into public.contacts (family_id, person_type_id, phone)
     values ('${familyId}', (select id from public.person_types where name = ${sqlText(personTypeName)}),
       '${phone}') returning id;`,
  );

  return contactId;
}

export async function seedServiceForYears(
  studyYearFrom: number | null,
  studyYearTo: number | null,
): Promise<string> {
  const serviceId = randomUUID();

  await runSql(
    `insert into public.services (id, name, study_year_from_id, study_year_to_id)
     values ('${serviceId}', 'service ${serviceId}', ${studyYearFrom ?? "null"}, ${studyYearTo ?? "null"});`,
  );

  return serviceId;
}

export async function seedGroup(serviceId: string): Promise<string> {
  const groupId = randomUUID();

  await runSql(
    `insert into public.groups (id, name, service_id)
     values ('${groupId}', 'group ${groupId}', '${serviceId}');`,
  );

  return groupId;
}

export async function seedClass(
  serviceId: string,
  studyYearFrom: number,
  studyYearTo: number,
): Promise<string> {
  const classId = randomUUID();

  await runSql(
    `insert into public.classes (id, name, service_id, service_study_year, service_study_year_to)
     values ('${classId}', 'class ${classId}', '${serviceId}', ${studyYearFrom}, ${studyYearTo});`,
  );

  return classId;
}

export async function tableRowOf(
  qualifiedTable: string,
  id: string,
): Promise<Record<string, unknown>> {
  const [[rowJson]] = await runSql(
    `select row_to_json(source_row)::text from ${qualifiedTable} as source_row where id = '${id}';`,
  );

  return JSON.parse(rowJson);
}

export async function softDeleteRow(qualifiedTable: string, id: string): Promise<void> {
  await runSql(`update ${qualifiedTable} set deleted_at = now() where id = '${id}';`);
}

export async function hardDeleteRow(qualifiedTable: string, id: string): Promise<void> {
  await runSql(`delete from ${qualifiedTable} where id = '${id}';`);
}
