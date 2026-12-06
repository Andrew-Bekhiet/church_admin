import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import { HasuraTableEvent, oldAndNewRowsOf } from "../domain/hasura_table_event";
import {
  APPROVED_PERMISSION,
  PERMISSIONS_DECIDING_ASSIGNMENTS,
  usersPermissionSourceRow,
} from "../domain/khen_etfi_user_source_rows";
import { syncAssignmentsOfUserToKhenEtfi } from "./sync_assignments_of_user_to_khen_etfi";
import { syncUserOfAccountWithUid } from "./sync_user_to_khen_etfi";

export async function syncUserAndAssignmentsOfPermissionsEvent(
  event: HasuraTableEvent,
  core: KhenEtfiCoreClient,
): Promise<void> {
  const permissionRows = oldAndNewRowsOf(event).map((row) => usersPermissionSourceRow.parse(row));
  const uidsOf = (permissions: readonly string[]) => new Set(
    permissionRows
      .filter((row) => permissions.includes(row.permission))
      .map((row) => row.uid),
  );
  const { eventTime } = event;

  for (const uid of uidsOf([APPROVED_PERMISSION])) {
    await syncUserOfAccountWithUid({ uid, eventTime, core });
  }

  for (const uid of uidsOf(PERMISSIONS_DECIDING_ASSIGNMENTS)) {
    await syncAssignmentsOfUserToKhenEtfi({ uid, eventTime, core });
  }
}
