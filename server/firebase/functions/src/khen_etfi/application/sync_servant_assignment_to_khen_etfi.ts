import { z } from "zod";
import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import { loadServantAssignment } from "../data/load_khen_etfi_servant_assignments";
import { HasuraTableEvent, oldAndNewRowsOf } from "../domain/hasura_table_event";
import { servantAssignmentRef } from "../domain/khen_etfi_ref";
import {
  currentServantAssignmentPayload,
  hasScopeStudyYearTheCoreCannotHold,
} from "../domain/khen_etfi_servant_assignment";
import {
  KhenEtfiSendOutcome,
  KhenEtfiSendRequest,
  recordAndSendCurrentRecordToKhenEtfi,
} from "./record_and_send_current_record_to_khen_etfi";

const usersAdminOnSourceRow = z.object({ permission_id: z.string() });

export async function syncServantAssignmentToKhenEtfi({
  permissionId,
  eventTime,
  core,
  skipUnchanged,
}: KhenEtfiSendRequest & { permissionId: string }): Promise<KhenEtfiSendOutcome> {
  return recordAndSendCurrentRecordToKhenEtfi({
    kind: "assignment",
    ref: servantAssignmentRef(permissionId),
    eventTime,
    core,
    skipUnchanged,
    currentPayload: async (sentBefore) => {
      const assignment = await loadServantAssignment(permissionId);

      if (assignment && hasScopeStudyYearTheCoreCannotHold(assignment)) {
        console.warn(
          "A servant assignment is limited to a study year the Khen Etfi Core cannot hold, " +
            "so it is not sent",
          { permissionId },
        );
      }

      return currentServantAssignmentPayload(assignment, sentBefore);
    },
  });
}

export async function syncServantAssignmentOfUsersAdminOnEvent(
  event: HasuraTableEvent,
  core: KhenEtfiCoreClient,
): Promise<void> {
  const permissionIds = new Set(
    oldAndNewRowsOf(event).map((row) => usersAdminOnSourceRow.parse(row).permission_id),
  );

  for (const permissionId of permissionIds) {
    await syncServantAssignmentToKhenEtfi({
      permissionId,
      eventTime: event.eventTime,
      core,
    });
  }
}
