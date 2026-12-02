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
  khenEtfiAccount,
  linkPersonToUser,
  recordSacramentDay,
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
  deletedPersonId: string;
  servant: { uid: string; authId: string; personId: string; permissionId: string };
  automatedAuthIds: string[];
}

export const MEMBER_PHONE = `+2010${String(Math.floor(Math.random() * 1e8)).padStart(8, "0")}`;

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

  await recordSacramentDay("history.confession_history", memberId, "2026-11-20", servantUser.uid);
  await recordSacramentDay("history.kodas_history", memberId, "2026-11-22", servantUser.uid);
  const khenEtfi = await khenEtfiAccount();
  await recordSacramentDay("history.confession_history", memberId, "2026-11-27", khenEtfi.uid);
  const maintenanceBot = await seedMaintenanceBotUser();

  return {
    serviceId,
    groupId,
    classId,
    deletedClassId,
    memberId,
    deletedPersonId,
    servant: {
      uid: servantUser.uid,
      authId: servantUser.authId as string,
      personId: servantPersonId,
      permissionId,
    },
    automatedAuthIds: [khenEtfi.authId as string, maintenanceBot.authId as string],
  };
}
