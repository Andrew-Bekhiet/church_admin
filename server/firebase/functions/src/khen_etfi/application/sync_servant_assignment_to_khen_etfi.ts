import { DateTime } from "luxon";
import { z } from "zod";
import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import { loadServantAssignment } from "../data/load_khen_etfi_servant_assignments";
import { HasuraTableEvent } from "../domain/hasura_table_event";
import { servantAssignmentRef } from "../domain/khen_etfi_ref";
import { currentServantAssignmentPayload } from "../domain/khen_etfi_servant_assignment";
import { sendCurrentRecordToKhenEtfi } from "./send_current_record_to_khen_etfi";

const usersAdminOnSourceRow = z.object({ permission_id: z.string() });

export async function syncServantAssignmentToKhenEtfi({
  permissionId,
  eventTime,
  core,
}: {
  permissionId: string;
  eventTime: DateTime;
  core: KhenEtfiCoreClient;
}): Promise<void> {
  await sendCurrentRecordToKhenEtfi({
    kind: "assignment",
    collection: "assignments",
    ref: servantAssignmentRef(permissionId),
    eventTime,
    core,
    currentPayload: async (sentBefore) =>
      currentServantAssignmentPayload(
        await loadServantAssignment(permissionId),
        sentBefore,
      ),
  });
}

export async function syncServantAssignmentOfUsersAdminOnEvent(
  event: HasuraTableEvent,
  core: KhenEtfiCoreClient,
): Promise<void> {
  const permissionIds = new Set(
    [event.oldRow, event.newRow]
      .filter((row) => row !== null)
      .map((row) => usersAdminOnSourceRow.parse(row).permission_id),
  );

  for (const permissionId of permissionIds) {
    await syncServantAssignmentToKhenEtfi({
      permissionId,
      eventTime: event.eventTime,
      core,
    });
  }
}
