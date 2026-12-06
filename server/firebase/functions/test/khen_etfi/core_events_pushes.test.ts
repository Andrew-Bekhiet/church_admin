import assert from "node:assert/strict";
import { Message } from "firebase-admin/messaging";
import { after, afterEach, before, describe, it, mock } from "node:test";
import { khenEtfiPushDeliveryWebhook } from "../../src/khen_etfi/khen_etfi_push_delivery_webhook";
import {
  ensureStudyYearsAndPersonTypesExist,
  newPushToken,
  pushTargetsOf,
  seedPermission,
  seedPushTarget,
} from "../support/local_hasura";
import { grantPermission, khenEtfiBot, seedPersonInFamily, seedUserAccount } from "../support/khen_etfi_seeds";
import {
  CoreEventEnvelope,
  configureCoreEventsSecret,
  coreEventOf,
  postSignedCoreEvent,
  storedCoreEventOf,
} from "../support/khen_etfi_core_events";
import {
  KhenEtfiTestEnvironment,
  hasuraEventsRecordedFor,
  latestHasuraEventRecordedFor,
  postHasuraEventTo,
  startKhenEtfiTestEnvironment,
} from "../support/khen_etfi_webhook";
import { fakeSend, sortedByTarget } from "../support/fake_push_send";

const PUSH_RECORDED_AT = "2026-12-02T10:00:01.123456";

describe("coreEvents for push.send", () => {
  let restoreSecret: () => void;
  let environment: KhenEtfiTestEnvironment;
  let botUid: string;

  before(async () => {
    restoreSecret = configureCoreEventsSecret();
    environment = await startKhenEtfiTestEnvironment();
    await ensureStudyYearsAndPersonTypesExist();
    botUid = (await khenEtfiBot()).uid;
  });

  after(async () => {
    restoreSecret();
    await environment.restore();
  });

  afterEach(() => mock.restoreAll());

  function pushEventOf(recipients: Record<string, unknown>): CoreEventEnvelope {
    return coreEventOf("push.send", {
      recipients,
      title: "طلبات ربط",
      body: "فيه طلب ربط جديد في فصلك",
      code: "coreLinkRequest",
      params: { cohort_id: "0193b1c2-80ca-7d35-8b9e-5ad84d826209", count: 3 },
    });
  }

  async function seedRecipientWithTargets(): Promise<{ uid: string; authId: string; token: string; installationId: string }> {
    const { uid, authId } = await seedUserAccount({ approved: true });
    const token = newPushToken();
    const installationId = newPushToken();
    await seedPushTarget(uid, { kind: "registration_token", token });
    await seedPushTarget(uid, { kind: "installation_id", token: installationId });

    return { uid, authId: authId!, token, installationId };
  }

  function pushInsertEventOf(eventId: string): Promise<unknown> {
    return latestHasuraEventRecordedFor({
      qualifiedTable: "integration.khen_etfi_pushes",
      op: "INSERT",
      rowId: eventId,
      createdAt: PUSH_RECORDED_AT,
    });
  }

  async function receiveThenDeliver(
    event: CoreEventEnvelope,
    send: ReturnType<typeof fakeSend>["send"],
  ): Promise<number> {
    await postSignedCoreEvent(event);

    return postHasuraEventTo(khenEtfiPushDeliveryWebhook(send), await pushInsertEventOf(event.id));
  }

  const expectedPayload = {
    notification: { title: "طلبات ربط", body: "فيه طلب ربط جديد في فصلك" },
    data: {
      code: "coreLinkRequest",
      params: { cohort_id: "0193b1c2-80ca-7d35-8b9e-5ad84d826209", count: 3 },
    },
  };

  function withParamsParsed(messages: Message[]): unknown[] {
    return messages.map((message) => ({
      ...message,
      data: { ...message.data, params: JSON.parse(message.data!.params) },
    }));
  }

  it("answers 200 having only recorded the push, which goes out later", async () => {
    const recipient = await seedRecipientWithTargets();
    const event = pushEventOf({ uids: [recipient.authId] });

    const status = await postSignedCoreEvent(event);

    assert.equal(status, 200);
    assert.deepEqual(await storedCoreEventOf(event.id), {
      type: "push.send",
      data: event.data,
      applied: false,
    });
  });

  it("sends the push to every device of the users named by Firebase uid, from the Khen Etfi bot", async () => {
    const first = await seedRecipientWithTargets();
    const second = await seedRecipientWithTargets();
    const outsider = await seedRecipientWithTargets();
    const fake = fakeSend();
    const event = pushEventOf({ uids: [first.authId, second.authId] });

    const status = await receiveThenDeliver(event, fake.send);

    const payload = { ...expectedPayload, data: { ...expectedPayload.data, senderUID: botUid } };
    assert.equal(status, 200);
    assert.deepEqual(withParamsParsed(sortedByTarget(fake.sent)), sortedByTarget([
      { ...payload, token: first.token },
      { ...payload, fid: first.installationId },
      { ...payload, token: second.token },
      { ...payload, fid: second.installationId },
    ] as unknown as Message[]));
    assert.ok(fake.sent.every((message) => !JSON.stringify(message).includes(outsider.token)));
  });

  it("sends the push to the holders of recipients.permission", async () => {
    const permission = await seedPermission();
    const holder = await seedRecipientWithTargets();
    await grantPermission(holder.uid, permission);
    const fake = fakeSend();

    await receiveThenDeliver(pushEventOf({ permission }), fake.send);

    assert.deepEqual(
      sortedByTarget(fake.sent).map((message) => ("fid" in message ? message.fid : (message as { token: string }).token)),
      [holder.installationId, holder.token].sort(),
    );
  });

  it("removes the devices Firebase reports unregistered", async () => {
    const recipient = await seedRecipientWithTargets();
    const fake = fakeSend({ [recipient.token]: "messaging/registration-token-not-registered" });

    await receiveThenDeliver(pushEventOf({ uids: [recipient.authId] }), fake.send);

    assert.deepEqual(await pushTargetsOf(recipient.uid), [
      { kind: "installation_id", token: recipient.installationId },
    ]);
  });

  it("sends nothing again when Hasura delivers the same push twice", async () => {
    const recipient = await seedRecipientWithTargets();
    const event = pushEventOf({ uids: [recipient.authId] });
    await receiveThenDeliver(event, fakeSend().send);
    const redelivery = fakeSend();

    const status = await postHasuraEventTo(khenEtfiPushDeliveryWebhook(redelivery.send), await pushInsertEventOf(event.id));

    assert.equal(status, 200);
    assert.deepEqual(redelivery.sent, []);
  });

  it("sends each message once when Hasura delivers the same push twice at the same time", async () => {
    const recipient = await seedRecipientWithTargets();
    const event = pushEventOf({ uids: [recipient.authId] });
    await postSignedCoreEvent(event);
    const pushInsert = await pushInsertEventOf(event.id);
    const fake = fakeSend();

    const statuses = await Promise.all([
      postHasuraEventTo(khenEtfiPushDeliveryWebhook(fake.send), pushInsert),
      postHasuraEventTo(khenEtfiPushDeliveryWebhook(fake.send), pushInsert),
    ]);

    assert.deepEqual(statuses, [200, 200]);
    assert.deepEqual(
      sortedByTarget(fake.sent).map((message) => ("fid" in message ? message.fid : (message as { token: string }).token)),
      [recipient.installationId, recipient.token].sort(),
    );
  });

  it("answers 503 when sending fails, then sends the push when Hasura retries", async () => {
    mock.method(console, "error", () => undefined);
    const recipient = await seedRecipientWithTargets();
    const event = pushEventOf({ uids: [recipient.authId] });
    await postSignedCoreEvent(event);
    const failingSend = () => Promise.reject(new Error("Firebase is unreachable"));
    const retry = fakeSend();

    const failedStatus = await postHasuraEventTo(khenEtfiPushDeliveryWebhook(failingSend), await pushInsertEventOf(event.id));
    const retriedStatus = await postHasuraEventTo(khenEtfiPushDeliveryWebhook(retry.send), await pushInsertEventOf(event.id));

    assert.deepEqual([failedStatus, retriedStatus], [503, 200]);
    assert.equal(retry.sent.length, 2);
  });

  it("answers 200 to a repeated push.send id and sends it once", async () => {
    const recipient = await seedRecipientWithTargets();
    const event = pushEventOf({ uids: [recipient.authId] });
    await receiveThenDeliver(event, fakeSend().send);
    const repeatDelivery = fakeSend();

    const status = await receiveThenDeliver(event, repeatDelivery.send);

    assert.equal(status, 200);
    assert.deepEqual(repeatDelivery.sent, []);
  });

  it("keeps the recipients and texts of a push out of the event Hasura records", async () => {
    const recipient = await seedRecipientWithTargets();
    const event = pushEventOf({ uids: [recipient.authId] });

    await postSignedCoreEvent(event);

    const recorded = await hasuraEventsRecordedFor({
      qualifiedTable: "integration.khen_etfi_pushes",
      op: "INSERT",
      rowId: event.id,
    });
    assert.deepEqual(recorded.map(({ event: { data } }) => data.new), [{ id: event.id }]);
  });

  it("records no event for a message that is not a push", async () => {
    const sacramentEvent = coreEventOf("sacrament.recorded", {
      person_ref: await seedPersonInFamily(),
      kind: "confession",
      date: "2026-11-20",
    });

    await postSignedCoreEvent(sacramentEvent);

    const recordedForEitherTable = await Promise.all(
      ["integration.khen_etfi_pushes", "integration.khen_etfi_core_events"].map((qualifiedTable) =>
        hasuraEventsRecordedFor({ qualifiedTable, op: "INSERT", rowId: sacramentEvent.id })
      ),
    );
    assert.deepEqual(recordedForEitherTable, [[], []]);
  });

  it("answers 401 and sends nothing for a wrong webhook secret", async () => {
    mock.method(console, "error", () => undefined);
    const recipient = await seedRecipientWithTargets();
    const event = pushEventOf({ uids: [recipient.authId] });
    await postSignedCoreEvent(event);
    const fake = fakeSend();

    const status = await postHasuraEventTo(
      khenEtfiPushDeliveryWebhook(fake.send),
      await pushInsertEventOf(event.id),
      "wrong-secret",
    );

    assert.equal(status, 401);
    assert.deepEqual(fake.sent, []);
  });
});
