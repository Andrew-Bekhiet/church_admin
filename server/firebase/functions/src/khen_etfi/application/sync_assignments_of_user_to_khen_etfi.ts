import { DateTime } from "luxon";
import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import { servantAssignmentPermissionIdsOfUser } from "../data/load_khen_etfi_servant_assignments";
import { syncServantAssignmentToKhenEtfi } from "./sync_servant_assignment_to_khen_etfi";

export async function syncAssignmentsOfUserToKhenEtfi({
  uid,
  eventTime,
  core,
}: {
  uid: string;
  eventTime: DateTime;
  core: KhenEtfiCoreClient;
}): Promise<void> {
  for (const permissionId of await servantAssignmentPermissionIdsOfUser(uid)) {
    await syncServantAssignmentToKhenEtfi({ permissionId, eventTime, core });
  }
}
