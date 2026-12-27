import { defineSecret } from "firebase-functions/params";
import { https } from "firebase-functions/v2";
import { hasuraAdminSecret } from "../platform/secrets";
import {
  notifyAppMaintainersOfUnsuccessfulStudyYearRoll,
} from "./application/notify_app_maintainers_of_unsuccessful_study_year_roll";
import { StudyYearRollRunRow, isUnsuccessful } from "./domain/study_year_roll_run";

const studyYearRollWebhookSecret = defineSecret(
  "STUDY_YEAR_ROLL_WEBHOOK_SECRET",
);

interface StudyYearRollRunInsertEvent {
  event: {
    op: string;
    data: {
      old: StudyYearRollRunRow | null;
      new: StudyYearRollRunRow | null;
    };
  };
}

export const notifyStudyYearRollFailure = https.onRequest(
  { secrets: [hasuraAdminSecret, studyYearRollWebhookSecret] },
  async (req, res) => {
    const configuredSecret = studyYearRollWebhookSecret.value();

    if (!configuredSecret) {
      console.error(
        "STUDY_YEAR_ROLL_WEBHOOK_SECRET is not configured, rejecting request",
      );
      res.status(401).send();

      return;
    }

    if (req.header("X-Study-Year-Roll-Secret") !== configuredSecret) {
      console.error("Invalid or missing study year roll webhook secret");
      res.status(401).send();

      return;
    }

    const run = (req.body as StudyYearRollRunInsertEvent).event?.data?.new;

    if (!run || !isUnsuccessful(run)) {
      res.status(200).send();

      return;
    }

    try {
      await notifyAppMaintainersOfUnsuccessfulStudyYearRoll(run);
    } catch (e) {
      console.error("Failed to send study year roll failure notification", e);
      res.status(500).send();

      return;
    }

    res.status(200).send();
  },
);
