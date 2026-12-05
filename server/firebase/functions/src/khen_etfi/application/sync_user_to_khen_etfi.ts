import { DateTime } from "luxon";
import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import { authIdOfUser, loadKhenEtfiUser } from "../data/load_khen_etfi_user";
import { HasuraTableEvent, oldAndNewRowsOf } from "../domain/hasura_table_event";
import { isValidKhenEtfiRef, userRef } from "../domain/khen_etfi_ref";
import { currentKhenEtfiUserPayload } from "../domain/khen_etfi_user";
import {
  APPROVED_PERMISSION,
  usersDataSourceRow,
  usersPermissionSourceRow,
} from "../domain/khen_etfi_user_source_rows";
import {
  KhenEtfiSendOutcome,
  KhenEtfiSendRequest,
  recordAndSendCurrentRecordToKhenEtfi,
} from "./record_and_send_current_record_to_khen_etfi";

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

export async function syncUsersOfUsersDataEvent(
  event: HasuraTableEvent,
  core: KhenEtfiCoreClient,
): Promise<void> {
  const authIds = new Set(
    oldAndNewRowsOf(event)
      .map((row) => usersDataSourceRow.parse(row).auth_id)
      .filter((authId) => authId !== null),
  );

  for (const authId of authIds) {
    await syncUserToKhenEtfi({ authId, eventTime: event.eventTime, core });
  }
}

export async function syncUserOfApprovalEvent(
  event: HasuraTableEvent,
  core: KhenEtfiCoreClient,
): Promise<void> {
  const uidsWhoseApprovalChanged = new Set(
    oldAndNewRowsOf(event)
      .map((row) => usersPermissionSourceRow.parse(row))
      .filter((row) => row.permission === APPROVED_PERMISSION)
      .map((row) => row.uid),
  );

  for (const uid of uidsWhoseApprovalChanged) {
    await syncUserOfAccountWithUid({ uid, eventTime: event.eventTime, core });
  }
}
