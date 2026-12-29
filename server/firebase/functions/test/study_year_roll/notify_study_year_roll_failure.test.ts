import assert from "node:assert/strict";
import type { Response } from "express";
import { Message, getMessaging } from "firebase-admin/messaging";
import type { Request } from "firebase-functions/v2/https";
import { afterEach, beforeEach, describe, it, vi } from "vitest";
import { notifyStudyYearRollFailure } from "../../src/study_year_roll/notify_study_year_roll_failure";
import "../support/fake_firebase";
import { fakeSend } from "../support/fake_push_send";
import { whileHasuraIsUnreachable } from "../support/faulty_hasura";
import { newPushToken, seedHumanUserHolding, seedPushTarget } from "../support/local_hasura";

const CONFIGURED_SECRET = "the-configured-study-year-roll-secret";

describe("notifyStudyYearRollFailure", () => {
  let maintainerInstallationId: string;
  let sent: Message[];

  beforeEach(async () => {
    process.env.STUDY_YEAR_ROLL_WEBHOOK_SECRET = CONFIGURED_SECRET;
    maintainerInstallationId = newPushToken();
    await seedPushTarget(await seedHumanUserHolding("appMaintenance"), {
      kind: "installation_id",
      token: maintainerInstallationId,
    });
    const fake = fakeSend();
    sent = fake.sent;
    vi.spyOn(getMessaging(), "sendEach").mockImplementation(fake.send);
  });

  afterEach(() => {
    delete process.env.STUDY_YEAR_ROLL_WEBHOOK_SECRET;
    vi.restoreAllMocks();
  });

  function messageToMaintainer(): Message | undefined {
    return sent.find((message) => "fid" in message && message.fid === maintainerInstallationId);
  }

  for (const { status, body, code } of [
    { status: "failed", body: "فشلت عملية ترحيل السنة الدراسية، يرجى المراجعة", code: "studyYearRollFailed" },
    {
      status: "missed",
      body: "لم يتم تنفيذ عملية ترحيل السنة الدراسية في موعدها، يرجى المراجعة",
      code: "studyYearRollMissed",
    },
  ]) {
    it(`tells whoever maintains the app about a roll that ${status}`, async () => {
      assert.equal(await post(insertOf({ status })), 200);

      assert.deepEqual(messageToMaintainer(), {
        fid: maintainerInstallationId,
        notification: { title: "تنبيه صيانة", body },
        data: { senderUID: "LOCAL_NOTIFICATION_SENDER_UID", code, seasonYear: "2026", status },
      });
    });
  }

  it("says nothing about a roll that succeeded, or an event without a run", async () => {
    assert.equal(await post(insertOf({ status: "succeeded" })), 200);
    assert.equal(await post({ event: { op: "DELETE", data: { old: null, new: null } } }), 200);
    assert.equal(await post({}), 200);

    assert.deepEqual(sent, []);
  });

  it("refuses a request without the configured secret, and every request while none is configured", async () => {
    assert.equal(await post(insertOf({ status: "failed" }), "another secret"), 401);
    assert.equal(await post(insertOf({ status: "failed" }), null), 401);
    delete process.env.STUDY_YEAR_ROLL_WEBHOOK_SECRET;
    assert.equal(await post(insertOf({ status: "failed" })), 401);

    assert.deepEqual(sent, []);
  });

  it("answers 500, so that Hasura retries, when it cannot find whom to tell", async () => {
    assert.equal(await whileHasuraIsUnreachable(() => post(insertOf({ status: "failed" }))), 500);
  });
});

function insertOf({ status }: { status: string }) {
  return {
    event: {
      op: "INSERT",
      data: {
        old: null,
        new: { id: 1, season_year: 2026, status, recorded_at: "2026-09-01T00:00:00Z", error: null, step_counts: null },
      },
    },
  };
}

function post(body: unknown, secret: string | null = CONFIGURED_SECRET): Promise<number> {
  return new Promise((resolve) => {
    let status = 200;
    const response = {
      status(code: number) {
        status = code;

        return response;
      },
      send: () => resolve(status),
    };

    void notifyStudyYearRollFailure(
      {
        method: "POST",
        body,
        header: (name: string) => (name === "X-Study-Year-Roll-Secret" ? secret ?? undefined : undefined),
      } as unknown as Request,
      response as unknown as Response,
    );
  });
}
