import { cairoTimeOf } from "../../platform/pure/cairo_time";
import { PushPayload } from "../../push/application/send_push_to_targets_and_prune_unregistered";
import {
  ScreenCaptureAttemptRow,
  ScreenCaptureAttemptsSummary,
  ScreenCaptureKind,
} from "./screen_capture_attempt";

const arabicPluralRules = new Intl.PluralRules("ar");

const ACTION_TEXT_BY_KIND: Record<ScreenCaptureKind, (count: number) => string> = {
  screenshot: (count) => `بأخذ ${screenshotsText(count)} من التطبيق`,
  screen_recording: (count) =>
    `بتسجيل أو عرض شاشة التطبيق${repetitionsSuffixUnlessOnce(count)}`,
};

export function screenCapturePushPayloadOf({
  attempt,
  userName,
  sameKindAttemptsThatDay,
}: {
  attempt: ScreenCaptureAttemptRow;
  userName: string;
  sameKindAttemptsThatDay: ScreenCaptureAttemptsSummary;
}): PushPayload {
  const { count, lastRecordedAt } = sameKindAttemptsThatDay;
  const actionText = ACTION_TEXT_BY_KIND[attempt.capture_kind](count);
  const replacementKey = replacementKeyOf(attempt);

  return {
    notification: {
      title: "تنبيه أمان",
      body: `قام ${userName} ${actionText} ${dayAndLastTimeText(count, lastRecordedAt)}`,
    },
    data: {
      senderUID: attempt.uid,
      code: "screenCaptureAttempt",
      captureKind: attempt.capture_kind,
      recordedAt: attempt.recorded_at,
    },
    android: { priority: "high", notification: { tag: replacementKey } },
    apns: { headers: { "apns-collapse-id": replacementKey } },
  };
}

function replacementKeyOf({ uid, capture_kind, recorded_at }: ScreenCaptureAttemptRow): string {
  const cairoDate = cairoTimeOf(recorded_at).toFormat("yyyyMMdd");

  return `${capture_kind}-${cairoDate}-${uid}`;
}

function dayAndLastTimeText(count: number, lastRecordedAt: string): string {
  const lastTime = cairoTimeOf(lastRecordedAt).setLocale("ar");
  const day = lastTime.toFormat("d MMMM");
  const timeOfDay = lastTime.toFormat("h:mm a");

  return count === 1
    ? `يوم ${day} الساعة ${timeOfDay}`
    : `يوم ${day}، آخر مرة الساعة ${timeOfDay}`;
}

function screenshotsText(count: number): string {
  switch (arabicPluralRules.select(count)) {
    case "one":
      return "لقطة شاشة";
    case "two":
      return "لقطتي شاشة";
    case "few":
      return `${count} لقطات شاشة`;
    default:
      return `${count} لقطة شاشة`;
  }
}

function repetitionsSuffixUnlessOnce(count: number): string {
  switch (arabicPluralRules.select(count)) {
    case "one":
      return "";
    case "two":
      return " مرتين";
    case "few":
      return ` ${count} مرات`;
    default:
      return ` ${count} مرة`;
  }
}
