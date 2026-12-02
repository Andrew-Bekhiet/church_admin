import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import { HasuraTableEvent } from "../domain/hasura_table_event";
import { personUserLinkSourceRow } from "../domain/khen_etfi_user_source_rows";
import { syncUserOfAccountWithUid } from "./sync_user_to_khen_etfi";

export async function syncUsersRelinkedByPersonsEvent(
  event: HasuraTableEvent,
  core: KhenEtfiCoreClient,
): Promise<void> {
  const oldUid = event.oldRow && personUserLinkSourceRow.parse(event.oldRow).uid;
  const newUid = event.newRow && personUserLinkSourceRow.parse(event.newRow).uid;

  if (oldUid === newUid) return;

  for (const uid of [oldUid, newUid]) {
    if (uid) await syncUserOfAccountWithUid({ uid, eventTime: event.eventTime, core });
  }
}
