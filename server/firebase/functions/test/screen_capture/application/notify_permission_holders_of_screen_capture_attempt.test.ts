import assert from "node:assert/strict";
import { beforeEach, describe, it } from "vitest";
import { Message } from "firebase-admin/messaging";
import {
  notifyPermissionHoldersOfScreenCaptureAttempt,
} from "../../../src/screen_capture/application/notify_permission_holders_of_screen_capture_attempt";
import {
  ScreenCaptureAttemptRow,
  ScreenCaptureKind,
} from "../../../src/screen_capture/domain/screen_capture_attempt";
import { fakeSend } from "../../support/fake_push_send";
import {
  newPushToken,
  seedHumanUser,
  seedHumanUserHolding,
  seedPushTarget,
  seedScreenCaptureAttempt,
} from "../../support/local_hasura";

describe("notifyPermissionHoldersOfScreenCaptureAttempt", () => {
  let holderInstallationId: string;

  beforeEach(async () => {
    holderInstallationId = newPushToken();
    const holder = await seedHumanUserHolding("screenCaptureNotifications");
    await seedPushTarget(holder, { kind: "installation_id", token: holderInstallationId });
  });

  it("tells the holder how many times the user captured the screen that Cairo day and when last", async () => {
    const uid = await seedHumanUser();
    await seedAttempt(uid, "2026-12-23T21:59:59+00:00");
    await seedAttempt(uid, "2026-12-23T22:00:00+00:00");
    await seedAttempt(uid, "2026-12-24T21:59:59+00:00");
    await seedAttempt(uid, "2026-12-24T22:00:00+00:00");
    await seedAttempt(uid, "2026-12-24T23:00:00+00:00");
    const latest = await seedAttempt(uid, "2026-12-24T12:00:00+00:00");

    assert.equal(await bodySentFor(latest), `قام user ${uid} بأخذ 3 لقطات شاشة من التطبيق يوم 24 ديسمبر، آخر مرة الساعة 11:59 م`);
  });

  it("ends a day whose midnight daylight saving skipped at the next midnight", async () => {
    const uid = await seedHumanUser();
    await seedAttempt(uid, "2026-04-24T21:30:00+00:00");
    const attempt = await seedAttempt(uid, "2026-04-24T12:00:00+00:00");

    assert.equal(await bodySentFor(attempt), `قام user ${uid} بأخذ لقطة شاشة من التطبيق يوم 24 أبريل الساعة 3:00 م`);
  });

  it("leaves out other users and other kinds of capture", async () => {
    const uid = await seedHumanUser();
    await seedAttempt(await seedHumanUser(), "2026-12-24T12:00:00+00:00");
    await seedAttempt(uid, "2026-12-24T12:00:00+00:00", "screen_recording");
    const screenshot = await seedAttempt(uid, "2026-12-24T12:00:01+00:00");

    assert.equal(await bodySentFor(screenshot), `قام user ${uid} بأخذ لقطة شاشة من التطبيق يوم 24 ديسمبر الساعة 2:00 م`);
  });

  it("counts later attempts and gives the last one's time when an earlier attempt is delivered late", async () => {
    const uid = await seedHumanUser();
    const delayed = await seedAttempt(uid, "2026-12-24T12:00:00+00:00");
    await seedAttempt(uid, "2026-12-24T12:07:00+00:00");

    assert.equal(await bodySentFor(delayed), `قام user ${uid} بأخذ لقطتي شاشة من التطبيق يوم 24 ديسمبر، آخر مرة الساعة 2:07 م`);
  });

  async function bodySentFor(attempt: ScreenCaptureAttemptRow): Promise<string | undefined> {
    const fake = fakeSend();
    await notifyPermissionHoldersOfScreenCaptureAttempt(attempt, fake.send);
    const isToHolder = (message: Message) =>
      "fid" in message && message.fid === holderInstallationId;

    return fake.sent.find(isToHolder)?.notification?.body;
  }
});

async function seedAttempt(
  uid: string,
  recordedAt: string,
  captureKind: ScreenCaptureKind = "screenshot",
): Promise<ScreenCaptureAttemptRow> {
  const id = await seedScreenCaptureAttempt(uid, captureKind, recordedAt);

  return { id, uid, capture_kind: captureKind, recorded_at: recordedAt };
}
