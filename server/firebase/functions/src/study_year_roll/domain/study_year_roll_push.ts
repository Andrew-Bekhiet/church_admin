import { PushPayload } from "../../push/domain/push_payload";
import { UnsuccessfulStudyYearRollRunRow } from "./study_year_roll_run";

const NON_USER_SENDER_UID = "LOCAL_NOTIFICATION_SENDER_UID";

const NOTICE_BY_STATUS: Record<UnsuccessfulStudyYearRollRunRow["status"], { code: string; body: string }> = {
  failed: {
    code: "studyYearRollFailed",
    body: "فشلت عملية ترحيل السنة الدراسية، يرجى المراجعة",
  },
  missed: {
    code: "studyYearRollMissed",
    body: "لم يتم تنفيذ عملية ترحيل السنة الدراسية في موعدها، يرجى المراجعة",
  },
};

export function studyYearRollPushPayloadOf(
  { season_year, status }: UnsuccessfulStudyYearRollRunRow,
): PushPayload {
  const { code, body } = NOTICE_BY_STATUS[status];

  return {
    notification: { title: "تنبيه صيانة", body },
    data: {
      senderUID: NON_USER_SENDER_UID,
      code,
      seasonYear: String(season_year),
      status,
    },
  };
}
