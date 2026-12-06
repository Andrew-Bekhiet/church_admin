import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import { HasuraTableEvent } from "../domain/hasura_table_event";
import { personUserLinkSourceRow } from "../domain/khen_etfi_user_source_rows";
import { syncAssignmentsOfUserToKhenEtfi } from "./sync_assignments_of_user_to_khen_etfi";
import { syncUserOfAccountWithUid } from "./sync_user_to_khen_etfi";

export async function syncUsersAndAssignmentsRelinkedByPersonsEvent(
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
    await syncAssignmentsOfUserToKhenEtfi({ uid, eventTime, core });
  }
}
