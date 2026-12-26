import { randomUUID } from "node:crypto";
import {
  AdminOnFixture,
  addPersonToGroup,
  addPersonToService,
  linkPersonToUser,
  seedServantAssignment,
} from "./khen_etfi_seeds";
import {
  PersonFixture,
  runSql,
  seedFamily,
  seedHumanUser,
  seedPerson,
  sqlText,
} from "./local_hasura";

export interface MeetingFixture {
  name?: string;
  studyYear?: number;
  isMale?: boolean;
  isArchived?: boolean;
}

export async function seedMeetingOf(
  container: { serviceId: string } | { groupId: string },
  { name, studyYear, isMale, isArchived = false }: MeetingFixture = {},
): Promise<string> {
  const meetingId = randomUUID();
  const [column, containerId] = "serviceId" in container
    ? ["service_id", container.serviceId]
    : ["group_id", container.groupId];

  await runSql(
    `insert into history.meetings (id, name, ${column}, service_study_year, service_gender, is_archived)
     values ('${meetingId}', ${sqlText(name ?? `meeting ${meetingId}`)}, '${containerId}',
       ${studyYear ?? "null"}, ${isMale ?? "null"}, ${isArchived});`,
  );

  return meetingId;
}

export async function seedPersonWithFamily(fixture: PersonFixture): Promise<string> {
  return seedPerson({ familyId: await seedFamily(), ...fixture });
}

export async function seedPersonInService(
  serviceId: string,
  fixture: PersonFixture,
): Promise<string> {
  const personId = await seedPersonWithFamily(fixture);
  await addPersonToService(personId, serviceId);

  return personId;
}

export async function seedPersonInGroup(
  { groupId, serviceId }: { groupId: string; serviceId: string },
  fixture: PersonFixture,
): Promise<string> {
  const personId = await seedPersonInService(serviceId, fixture);
  await addPersonToGroup(personId, groupId);

  return personId;
}

export interface SeededServant {
  uid: string;
  personId: string;
  name: string;
}

export async function seedServant(
  firstName: string,
  ...adminOn: AdminOnFixture[]
): Promise<SeededServant> {
  const name = `${firstName} ${randomUUID()}`;
  const [uid, personId] = await Promise.all([seedHumanUser(), seedPersonWithFamily({ name })]);
  await linkPersonToUser(personId, uid);
  for (const scope of adminOn) await seedServantAssignment(uid, scope);

  return { uid, personId, name };
}

export async function seedExporterOf(...adminOn: AdminOnFixture[]): Promise<string> {
  const uid = await seedHumanUser();
  for (const scope of adminOn) {
    await seedServantAssignment(uid, scope, { allowExportAttendance: true });
  }

  return uid;
}

export async function seedChurchWideExporter(): Promise<string> {
  const uid = await seedHumanUser();
  await grantPermissions(uid, "readAllData", "exportAllAttendance");

  return uid;
}

export async function grantPermissions(
  uid: string,
  ...permissions: string[]
): Promise<void> {
  await runSql(
    `insert into auth.users_permissions (uid, permission) values
     ${permissions.map((permission) => `('${uid}', '${permission}')`).join(", ")};`,
  );
}
