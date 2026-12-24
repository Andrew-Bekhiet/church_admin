import { PushPayload } from "../../push/send_push_to_targets_and_prune_unregistered";
import { cairoDayOf } from "./cairo_day";
import { ScreenCaptureAttemptRow, ScreenCaptureKind } from "./screen_capture_attempt";

const arabicPluralRules = new Intl.PluralRules("ar");

const BODY_BY_KIND: Record<
  ScreenCaptureKind,
  (userName: string, sameKindAttemptsThatDay: number) => string
> = {
  screenshot: (userName, sameKindAttemptsThatDay) =>
    `قام ${userName} بأخذ ${screenshotsText(sameKindAttemptsThatDay)} من التطبيق اليوم`,
  screen_recording: (userName, sameKindAttemptsThatDay) =>
    `قام ${userName} بتسجيل أو عرض شاشة التطبيق${repetitionsSuffixUnlessOnce(sameKindAttemptsThatDay)} اليوم`,
};

export function screenCapturePushPayloadOf({
  attempt,
  userName,
  sameKindAttemptsThatDay,
}: {
  attempt: ScreenCaptureAttemptRow;
  userName: string;
  sameKindAttemptsThatDay: number;
}): PushPayload {
  const replacementKey = replacementKeyOf(attempt);

  return {
    notification: {
      title: "تنبيه أمان",
      body: BODY_BY_KIND[attempt.capture_kind](userName, sameKindAttemptsThatDay),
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
  const cairoDate = cairoDayOf(recorded_at).start.toFormat("yyyyMMdd");

  return `${capture_kind}-${cairoDate}-${uid}`;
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
