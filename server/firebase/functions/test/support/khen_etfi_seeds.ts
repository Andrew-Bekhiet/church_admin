import { randomUUID } from "node:crypto";
import {
  PersonFixture,
  runSql,
  seedFamily,
  seedPerson,
  sqlText,
} from "./local_hasura";

export async function seedKhenEtfiSyncState(
  kind: string,
  ref: string,
  payload: unknown,
  updatedAt: string,
): Promise<void> {
  await runSql(
    `insert into integration.khen_etfi_sync_state (kind, ref, payload, updated_at)
     values (${sqlText(kind)}, ${sqlText(ref)}, ${sqlText(JSON.stringify(payload))}::jsonb, '${updatedAt}');`,
  );
}

export interface StoredKhenEtfiSyncState {
  payload: unknown;
  updatedAt: string;
}

export async function khenEtfiSyncStateOf(
  kind: string,
  ref: string,
): Promise<StoredKhenEtfiSyncState | undefined> {
  const rows = await runSql(
    `select payload::text, to_char(updated_at at time zone 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"')
     from integration.khen_etfi_sync_state
     where kind = ${sqlText(kind)} and ref = ${sqlText(ref)};`,
  );

  return rows.map(([payload, updatedAt]) => ({
    payload: JSON.parse(payload),
    updatedAt,
  }))[0];
}

export async function seedPersonInFamily(fixture: PersonFixture = {}): Promise<string> {
  return seedPerson({ familyId: await seedFamily(), ...fixture });
}

export interface SeededUser {
  uid: string;
  authId: string | null;
}

export async function seedUserAccount({
  approved = false,
  authId = `auth-${randomUUID()}`,
}: { approved?: boolean; authId?: string | null } = {}): Promise<SeededUser> {
  const uid = randomUUID();

  await runSql(
    `insert into auth.users_data (uid, name, email, auth_id)
     values ('${uid}', 'user ${uid}', '${uid}@test.local', ${authId === null ? "null" : sqlText(authId)});`,
  );

  if (approved) await grantPermission(uid, "approved");

  return { uid, authId };
}

export async function seedMaintenanceBotUser(): Promise<SeededUser> {
  await runSql(
    `insert into auth.users_data (name, auth_id, user_type)
     values ('maintenance bot', 'non-human:maintenance_bot', 'maintenance_bot')
     on conflict do nothing;`,
  );
  const [[uid]] = await runSql(
    "select uid from auth.users_data where user_type = 'maintenance_bot';",
  );

  return { uid, authId: "non-human:maintenance_bot" };
}

export async function khenEtfiBot(): Promise<SeededUser> {
  const [[uid, authId]] = await runSql(
    "select uid, auth_id from auth.users_data where user_type = 'khen_etfi_bot';",
  );

  return { uid, authId };
}

export async function grantPermission(uid: string, permission: string): Promise<void> {
  await runSql(
    `insert into auth.users_permissions (uid, permission) values ('${uid}', ${sqlText(permission)});`,
  );
}

export async function revokePermission(uid: string, permission: string): Promise<void> {
  await runSql(
    `delete from auth.users_permissions where uid = '${uid}' and permission = ${sqlText(permission)};`,
  );
}

export async function linkPersonToUser(personId: string, uid: string | null): Promise<void> {
  await runSql(
    `update public.persons set uid = ${uid === null ? "null" : `'${uid}'`} where id = '${personId}';`,
  );
}

export async function rowsWhere(
  qualifiedTable: string,
  condition: string,
): Promise<Record<string, unknown>[]> {
  const rows = await runSql(
    `select row_to_json(source_row)::text from ${qualifiedTable} as source_row where ${condition};`,
  );

  return rows.map(([rowJson]) => JSON.parse(rowJson));
}

export async function rowWhere(
  qualifiedTable: string,
  condition: string,
): Promise<Record<string, unknown>> {
  const [row] = await rowsWhere(qualifiedTable, condition);

  if (!row) throw new Error(`No row in ${qualifiedTable} where ${condition}`);

  return row;
}

export async function addPersonToService(personId: string, serviceId: string): Promise<void> {
  await runSql(
    `insert into public.persons_services (person_id, service_id) values ('${personId}', '${serviceId}');`,
  );
}

export async function addPersonToGroup(personId: string, groupId: string): Promise<void> {
  await runSql(
    `insert into public.persons_groups (person_id, group_id) values ('${personId}', '${groupId}');`,
  );
}

export async function seedArea(): Promise<string> {
  const [[areaId]] = await runSql(
    "insert into public.areas (name) values ('area') returning id;",
  );

  return areaId;
}

export type AdminOnFixture =
  | { serviceId: string; serviceGender?: boolean | null; serviceStudyYear?: number | null }
  | { groupId: string }
  | { areaId: string };

export interface ServantAssignmentFixture {
  allowEdit?: boolean;
  allowExport?: boolean;
  allowExportAttendance?: boolean;
  adminOnUsers?: boolean;
}

function adminOnColumnValuesOf(
  adminOn: AdminOnFixture,
  {
    allowEdit = false,
    allowExport = false,
    allowExportAttendance = false,
    adminOnUsers = false,
  }: ServantAssignmentFixture,
): Record<string, string> {
  const sqlBoolean = (value: boolean | null | undefined) => (value == null ? "null" : String(value));
  const isService = "serviceId" in adminOn;
  const isGroup = "groupId" in adminOn;
  const isArea = "areaId" in adminOn;
  const scopedFlag = (applies: boolean, value: boolean) => (applies ? String(value) : "null");

  return {
    admin_on_service: isService ? `'${adminOn.serviceId}'` : "null",
    service_gender: isService ? sqlBoolean(adminOn.serviceGender) : "null",
    service_study_year: isService ? String(adminOn.serviceStudyYear ?? "null") : "null",
    service_allow_edit: scopedFlag(isService, allowEdit),
    service_allow_export: scopedFlag(isService, allowExport),
    service_allow_export_attendance: scopedFlag(isService, allowExportAttendance),
    service_admin_on_users: scopedFlag(isService, adminOnUsers),
    admin_on_group: isGroup ? `'${adminOn.groupId}'` : "null",
    group_allow_edit: scopedFlag(isGroup, allowEdit),
    group_allow_export: scopedFlag(isGroup, allowExport),
    group_allow_export_attendance: scopedFlag(isGroup, allowExportAttendance),
    group_admin_on_users: scopedFlag(isGroup, adminOnUsers),
    admin_on_area: isArea ? `'${adminOn.areaId}'` : "null",
    area_allow_edit: scopedFlag(isArea, allowEdit),
    area_allow_export: scopedFlag(isArea, allowExport),
    area_admin_on_users: scopedFlag(isArea, adminOnUsers),
  };
}

export async function seedServantAssignment(
  uid: string,
  adminOn: AdminOnFixture,
  fixture: ServantAssignmentFixture = {},
): Promise<string> {
  const columnValues = adminOnColumnValuesOf(adminOn, fixture);
  const [[permissionId]] = await runSql(
    `insert into auth.users_admin_on (uid, ${Object.keys(columnValues).join(", ")})
     values ('${uid}', ${Object.values(columnValues).join(", ")})
     returning permission_id;`,
  );

  return permissionId;
}

export async function reassignServantAssignment(
  permissionId: string,
  adminOn: AdminOnFixture,
  fixture: ServantAssignmentFixture = {},
): Promise<void> {
  const assignments = Object.entries(adminOnColumnValuesOf(adminOn, fixture))
    .map(([column, value]) => `${column} = ${value}`)
    .join(", ");

  await runSql(
    `update auth.users_admin_on set ${assignments} where permission_id = '${permissionId}';`,
  );
}

export async function recordSacramentDay(
  qualifiedTable: "history.confession_history" | "history.kodas_history",
  personId: string,
  day: string,
  recordedBy: string,
): Promise<string> {
  const [[rowId]] = await runSql(
    `insert into history.attendance_days (day) values ('${day}') on conflict do nothing;
     insert into ${qualifiedTable} (day_id, person_id, recorded_by)
     values ('${day}', '${personId}', '${recordedBy}') returning id;`,
  );

  return rowId;
}

export async function clearKhenEtfiSyncState(): Promise<void> {
  await runSql("delete from integration.khen_etfi_sync_state;");
}

export async function revokeChurchWideGrantsOfEveryUser(): Promise<void> {
  await runSql(
    "delete from auth.users_permissions where permission in ('readAllData', 'writeAllData', 'manageAllUsers');",
  );
}

export async function khenEtfiSyncStateRowCount(): Promise<number> {
  const [[count]] = await runSql("select count(*) from integration.khen_etfi_sync_state;");

  return Number(count);
}
