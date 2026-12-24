import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { screenCapturePushPayloadOf } from "../../src/screen_capture/domain/screen_capture_push";
import { ScreenCaptureKind } from "../../src/screen_capture/domain/screen_capture_attempt";

const APNS_COLLAPSE_ID_MAX_BYTES = 64;

const attempt = {
  id: 1,
  uid: "00000000-0000-4000-8000-000000000001",
  capture_kind: "screenshot" as ScreenCaptureKind,
  recorded_at: "2026-12-24T19:55:54.616706+00:00",
};

describe("screenCapturePushPayloadOf", () => {
  const bodyByKindAndCount: [ScreenCaptureKind, number, string][] = [
    ["screenshot", 1, "قام مينا بأخذ لقطة شاشة من التطبيق اليوم"],
    ["screenshot", 2, "قام مينا بأخذ لقطتي شاشة من التطبيق اليوم"],
    ["screenshot", 3, "قام مينا بأخذ 3 لقطات شاشة من التطبيق اليوم"],
    ["screenshot", 11, "قام مينا بأخذ 11 لقطة شاشة من التطبيق اليوم"],
    ["screenshot", 24, "قام مينا بأخذ 24 لقطة شاشة من التطبيق اليوم"],
    ["screenshot", 100, "قام مينا بأخذ 100 لقطة شاشة من التطبيق اليوم"],
    ["screen_recording", 1, "قام مينا بتسجيل أو عرض شاشة التطبيق اليوم"],
    ["screen_recording", 2, "قام مينا بتسجيل أو عرض شاشة التطبيق مرتين اليوم"],
    ["screen_recording", 3, "قام مينا بتسجيل أو عرض شاشة التطبيق 3 مرات اليوم"],
    ["screen_recording", 24, "قام مينا بتسجيل أو عرض شاشة التطبيق 24 مرة اليوم"],
  ];

  for (const [kind, count, body] of bodyByKindAndCount) {
    it(`words ${count} ${kind} attempts in Arabic`, () => {
      const push = pushOf({ capture_kind: kind }, count);

      assert.equal(push.notification?.body, body);
    });
  }

  it("replaces the earlier notification of the same user, kind and Cairo day", () => {
    const first = replacementKeysOf(pushOf({ recorded_at: "2026-12-24T08:00:00+00:00" }));
    const later = replacementKeysOf(pushOf({ recorded_at: "2026-12-24T21:59:59+00:00" }));

    assert.deepEqual(later, first);
    assert.ok(first.android);
    assert.equal(first.apns, first.android);
  });

  it("keeps the notifications of another day, kind or user", () => {
    const keys = [
      pushOf({ recorded_at: "2026-12-24T21:59:59+00:00" }),
      pushOf({ recorded_at: "2026-12-24T22:00:00+00:00" }),
      pushOf({ recorded_at: "2026-12-24T21:59:59+00:00", capture_kind: "screen_recording" }),
      pushOf({ recorded_at: "2026-12-24T21:59:59+00:00", uid: "00000000-0000-4000-8000-000000000002" }),
    ].map((push) => replacementKeysOf(push).android);

    assert.equal(new Set(keys).size, keys.length);
  });

  it("fits the longest key into an APNs collapse id", () => {
    const { apns } = replacementKeysOf(pushOf({ capture_kind: "screen_recording" }));

    assert.ok(apns);
    assert.ok(Buffer.byteLength(apns) <= APNS_COLLAPSE_ID_MAX_BYTES);
  });
});

function pushOf(changes: Partial<typeof attempt>, sameKindAttemptsThatDay = 1) {
  return screenCapturePushPayloadOf({
    attempt: { ...attempt, ...changes },
    userName: "مينا",
    sameKindAttemptsThatDay,
  });
}

function replacementKeysOf(push: ReturnType<typeof screenCapturePushPayloadOf>) {
  return {
    android: push.android?.notification?.tag,
    apns: push.apns?.headers?.["apns-collapse-id"],
  };
}
