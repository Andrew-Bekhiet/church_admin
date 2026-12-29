import { sendPushToHoldersOfAnyPermissionAndPruneUnregistered } from "../../push/application/send_push_to_holders_of_any_permission_and_prune_unregistered";
import { studyYearRollPushPayloadOf } from "../domain/study_year_roll_push";
import { UnsuccessfulStudyYearRollRunRow } from "../domain/study_year_roll_run";

const APP_MAINTENANCE_PERMISSION_NAME = "appMaintenance";

export async function notifyAppMaintainersOfUnsuccessfulStudyYearRoll(
  run: UnsuccessfulStudyYearRollRunRow,
): Promise<void> {
  const { targetCount, deliveryErrors } =
    await sendPushToHoldersOfAnyPermissionAndPruneUnregistered({
      permissions: [APP_MAINTENANCE_PERMISSION_NAME],
      buildPayload: () => studyYearRollPushPayloadOf(run),
    });

  if (targetCount === 0) {
    console.error("No app maintenance recipients for study year roll run", run.id);
  }

  if (deliveryErrors.length > 0) {
    console.error("Failed to deliver some study year roll notifications", deliveryErrors);
  }
}
