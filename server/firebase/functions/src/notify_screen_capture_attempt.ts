import { defineSecret } from "firebase-functions/params";
import { https } from "firebase-functions/v2";
import { notifyPermissionHoldersOfScreenCaptureAttempt } from "./screen_capture/application/notify_permission_holders_of_screen_capture_attempt";
import { ScreenCaptureAttemptRow } from "./screen_capture/domain/screen_capture_attempt";
import { hasuraAdminSecret } from "./secrets";

const screenCaptureWebhookSecret = defineSecret(
  "SCREEN_CAPTURE_WEBHOOK_SECRET",
);

interface ScreenCaptureAttemptInsertEvent {
  event: {
    op: string;
    data: {
      old: ScreenCaptureAttemptRow | null;
      new: ScreenCaptureAttemptRow | null;
    };
  };
}

export const notifyScreenCaptureAttempt = https.onRequest(
  { secrets: [hasuraAdminSecret, screenCaptureWebhookSecret], concurrency: 1 },
  async (req, res) => {
    const configuredSecret = screenCaptureWebhookSecret.value();

    if (!configuredSecret) {
      console.error(
        "SCREEN_CAPTURE_WEBHOOK_SECRET is not configured, rejecting request",
      );
      res.status(401).send();

      return;
    }

    if (req.header("X-Screen-Capture-Secret") !== configuredSecret) {
      console.error("Invalid or missing screen capture webhook secret");
      res.status(401).send();

      return;
    }

    const attempt = (req.body as ScreenCaptureAttemptInsertEvent).event?.data
      ?.new;

    if (!attempt) {
      res.status(200).send();

      return;
    }

    try {
      await notifyPermissionHoldersOfScreenCaptureAttempt(attempt);
    } catch (e) {
      console.error("Failed to send screen capture attempt notification", e);
      res.status(500).send();

      return;
    }

    res.status(200).send();
  },
);
