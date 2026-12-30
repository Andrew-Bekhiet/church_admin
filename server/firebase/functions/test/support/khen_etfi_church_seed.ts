import { KhenEtfiSacramentDate } from "../../src/khen_etfi/domain/khen_etfi_sacrament";
import {
  seedClass,
  seedGroup,
  seedOwnContact,
  seedServiceForYears,
  softDeletePerson,
  softDeleteRow,
} from "./local_hasura";
import {
  addPersonToGroup,
  addPersonToService,
  grantPermission,
  khenEtfiBot,
  linkPersonToUser,
  recordSacramentDay,
  seedArea,
  seedMaintenanceBotUser,
  seedPersonInFamily,
  seedServantAssignment,
  seedUserAccount,
} from "./khen_etfi_seeds";

export interface SeededChurch {
  serviceId: string;
  groupId: string;
  classId: string;
  deletedClassId: string;
  memberId: string;
  memberSacramentDatesRecordedInChurchAdmin: KhenEtfiSacramentDate[];
  memberSacramentDateRecordedByKhenEtfi: KhenEtfiSacramentDate;
  deletedPersonId: string;
  servant: { uid: string; authId: string; personId: string; permissionId: string };
  unsendablePermissionIds: string[];
  priest: { uid: string; personId: string };
  churchWideViewer: { uid: string; personId: string };
  khenEtfiBotAuthId: string;
  maintenanceBotAuthId: string;
}

const KG_1_STUDY_YEAR_ORDER = -1;

export const MEMBER_PHONE = `+2010${String(Math.floor(Math.random() * 1e8)).padStart(8, "0")}`;

const SACRAMENT_HISTORY_TABLE_OF_KIND = {
  confession: "history.confession_history",
  communion: "history.kodas_history",
} as const;

export async function recordSacramentDate(
  personId: string,
  { kind, date }: KhenEtfiSacramentDate,
  recordedBy: string,
): Promise<string> {
  return recordSacramentDay(SACRAMENT_HISTORY_TABLE_OF_KIND[kind], personId, date, recordedBy);
}

async function seedApprovedUserWithAPersonHolding(
  grants: readonly string[],
): Promise<{ uid: string; personId: string }> {
  const { uid } = await seedUserAccount({ approved: true });
  const personId = await seedPersonInFamily();
  await linkPersonToUser(personId, uid);
  for (const grant of grants) await grantPermission(uid, grant);

  return { uid, personId };
}

export async function seedSmallChurch(): Promise<SeededChurch> {
  const serviceId = await seedServiceForYears(4, 6);
  const groupId = await seedGroup(serviceId);
  const classId = await seedClass(serviceId, 4, 4);
  const deletedClassId = await seedClass(serviceId, 5, 5);
  await softDeleteRow("public.classes", deletedClassId);

  const memberId = await seedPersonInFamily({ studyYear: 4 });
  await seedOwnContact(memberId, MEMBER_PHONE, true);
  await addPersonToService(memberId, serviceId);
  await addPersonToGroup(memberId, groupId);

  const deletedPersonId = await seedPersonInFamily({ studyYear: 4 });
  await softDeletePerson(deletedPersonId);

  const servantUser = await seedUserAccount({ approved: true });
  const servantPersonId = await seedPersonInFamily();
  await linkPersonToUser(servantPersonId, servantUser.uid);
  const permissionId = await seedServantAssignment(
    servantUser.uid,
    { serviceId },
    { allowEdit: true },
  );
  const unapprovedServant = await seedUserAccount();
  await linkPersonToUser(await seedPersonInFamily(), unapprovedServant.uid);
  const unsendablePermissionIds = [
    await seedServantAssignment(unapprovedServant.uid, { serviceId }),
    await seedServantAssignment(servantUser.uid, {
      serviceId: await seedServiceForYears(4, 6),
      serviceStudyYear: KG_1_STUDY_YEAR_ORDER,
    }),
    await seedServantAssignment(servantUser.uid, { areaId: await seedArea() }),
  ];
  const priest = await seedApprovedUserWithAPersonHolding(["readAllData", "writeAllData", "manageAllUsers"]);
  const churchWideViewer = await seedApprovedUserWithAPersonHolding(["readAllData"]);

  const memberSacramentDatesRecordedInChurchAdmin: KhenEtfiSacramentDate[] = [
    { kind: "confession", date: "2026-11-20" },
    { kind: "communion", date: "2026-11-22" },
  ];
  for (const date of memberSacramentDatesRecordedInChurchAdmin) {
    await recordSacramentDate(memberId, date, servantUser.uid);
  }
  const khenEtfi = await khenEtfiBot();
  const memberSacramentDateRecordedByKhenEtfi: KhenEtfiSacramentDate = {
    kind: "confession",
    date: "2026-11-27",
  };
  await recordSacramentDate(memberId, memberSacramentDateRecordedByKhenEtfi, khenEtfi.uid);
  const maintenanceBot = await seedMaintenanceBotUser();

  return {
    serviceId,
    groupId,
    classId,
    deletedClassId,
    memberId,
    memberSacramentDatesRecordedInChurchAdmin,
    memberSacramentDateRecordedByKhenEtfi,
    deletedPersonId,
    servant: {
      uid: servantUser.uid,
      authId: servantUser.authId as string,
      personId: servantPersonId,
      permissionId,
    },
    unsendablePermissionIds,
    priest,
    churchWideViewer,
    khenEtfiBotAuthId: khenEtfi.authId as string,
    maintenanceBotAuthId: maintenanceBot.authId as string,
  };
}
