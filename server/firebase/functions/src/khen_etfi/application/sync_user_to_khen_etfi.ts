import { DateTime } from "luxon";
import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import { authIdOfUser, loadKhenEtfiUser } from "../data/load_khen_etfi_user";
import { HasuraTableEvent, oldAndNewRowsOf } from "../domain/hasura_table_event";
import { isValidKhenEtfiRef, userRef } from "../domain/khen_etfi_ref";
import { currentKhenEtfiUserPayload } from "../domain/khen_etfi_user";
import { usersDataSourceRow } from "../domain/khen_etfi_user_source_rows";
import {
  KhenEtfiSendOutcome,
  KhenEtfiSendRequest,
  recordAndSendCurrentRecordToKhenEtfi,
} from "./record_and_send_current_record_to_khen_etfi";
import { syncAssignmentsOfUserToKhenEtfi } from "./sync_assignments_of_user_to_khen_etfi";

export async function syncUserToKhenEtfi({
  authId,
  eventTime,
  core,
  skipUnchanged,
}: KhenEtfiSendRequest & { authId: string }): Promise<KhenEtfiSendOutcome> {
  if (!isValidKhenEtfiRef(authId)) {
    console.error("A user's auth_id cannot be a Khen Etfi ref, not sending it", {
      authIdLength: authId.length,
    });

    return "not_sent";
  }

  return recordAndSendCurrentRecordToKhenEtfi({
    kind: "user",
    ref: userRef(authId),
    eventTime,
    core,
    skipUnchanged,
    currentPayload: async (sentBefore) =>
      currentKhenEtfiUserPayload(await loadKhenEtfiUser(authId), sentBefore),
  });
}

export async function syncUserOfAccountWithUid({
  uid,
  eventTime,
  core,
}: {
  uid: string;
  eventTime: DateTime;
  core: KhenEtfiCoreClient;
}): Promise<void> {
  const authId = await authIdOfUser(uid);

  if (authId !== null) await syncUserToKhenEtfi({ authId, eventTime, core });
}

export async function syncUsersAndAssignmentsOfUsersDataEvent(
  event: HasuraTableEvent,
  core: KhenEtfiCoreClient,
): Promise<void> {
  const usersDataRows = oldAndNewRowsOf(event).map((row) => usersDataSourceRow.parse(row));
  const authIds = new Set(
    usersDataRows.map((row) => row.auth_id).filter((authId) => authId !== null),
  );
  const uids = new Set(usersDataRows.map((row) => row.uid));
  const { eventTime } = event;

  for (const authId of authIds) {
    await syncUserToKhenEtfi({ authId, eventTime, core });
  }

  for (const uid of uids) {
    await syncAssignmentsOfUserToKhenEtfi({ uid, eventTime, core });
  }
}
