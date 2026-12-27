import { getUserName } from "../../auth/data/accounts";
import { sendPushToHoldersOfAnyPermissionAndPruneUnregistered } from "../../push/application/send_push_to_holders_of_any_permission_and_prune_unregistered";
import { SendPushMessages } from "../../push/application/send_push_to_targets_and_prune_unregistered";
import { summarizeScreenCaptureAttemptsOfSameUserKindAndCairoDay } from "../data/summarize_screen_capture_attempts_of_same_user_kind_and_cairo_day";
import { ScreenCaptureAttemptRow } from "../domain/screen_capture_attempt";
import { screenCapturePushPayloadOf } from "../domain/screen_capture_push";

const SCREEN_CAPTURE_NOTIFICATIONS_PERMISSION = "screenCaptureNotifications";

export async function notifyPermissionHoldersOfScreenCaptureAttempt(
  attempt: ScreenCaptureAttemptRow,
  send?: SendPushMessages,
): Promise<void> {
  const { targetCount, messageIds, deliveryErrors } =
    await sendPushToHoldersOfAnyPermissionAndPruneUnregistered({
      permissions: [SCREEN_CAPTURE_NOTIFICATIONS_PERMISSION],
      buildPayload: async () => {
        const [userName, sameKindAttemptsThatDay] = await Promise.all([
          getUserName(attempt.uid),
          summarizeScreenCaptureAttemptsOfSameUserKindAndCairoDay(attempt),
        ]);

        return screenCapturePushPayloadOf({
          attempt,
          userName: userName ?? "مستخدم غير معروف",
          sameKindAttemptsThatDay,
        });
      },
      send,
    });

  console.log("Sent screen capture notifications", {
    attemptId: attempt.id,
    targetCount,
    messageIds,
  });

  if (deliveryErrors.length > 0) {
    console.error(
      "Failed to deliver some screen capture notifications",
      deliveryErrors,
    );
  }
}
