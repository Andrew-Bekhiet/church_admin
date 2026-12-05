import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import { servantAssignmentPermissionIdsOfUser } from "../data/load_khen_etfi_servant_assignments";
import { HasuraTableEvent } from "../domain/hasura_table_event";
import { personUserLinkSourceRow } from "../domain/khen_etfi_user_source_rows";
import { syncServantAssignmentToKhenEtfi } from "./sync_servant_assignment_to_khen_etfi";
import { syncUserOfAccountWithUid } from "./sync_user_to_khen_etfi";

export async function syncUsersAndServantAssignmentsRelinkedByPersonsEvent(
  event: HasuraTableEvent,
  core: KhenEtfiCoreClient,
): Promise<void> {
  const oldUid = event.oldRow && personUserLinkSourceRow.parse(event.oldRow).uid;
  const newUid = event.newRow && personUserLinkSourceRow.parse(event.newRow).uid;
  const { eventTime } = event;

  if (oldUid === newUid) return;

  for (const uid of [oldUid, newUid]) {
    if (!uid) continue;

    await syncUserOfAccountWithUid({ uid, eventTime, core });

    for (const permissionId of await servantAssignmentPermissionIdsOfUser(uid)) {
      await syncServantAssignmentToKhenEtfi({ permissionId, eventTime, core });
    }
  }
}
