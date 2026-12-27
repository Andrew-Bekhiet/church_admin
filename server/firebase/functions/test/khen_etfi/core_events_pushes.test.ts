import assert from "node:assert/strict";
import { Message } from "firebase-admin/messaging";
import { afterAll, afterEach, beforeAll, describe, it, vi } from "vitest";
import { khenEtfiPushDeliveryWebhook } from "../../src/khen_etfi/khen_etfi_push_delivery_webhook";
import {
  ensureStudyYearsAndPersonTypesExist,
  newPushToken,
  pushTargetsOf,
  seedGroup,
  seedPushTarget,
  seedService,
} from "../support/local_hasura";
import {
  AdminOnFixture,
  ServantAssignmentFixture,
  grantPermission,
  khenEtfiBot,
  linkPersonToUser,
  seedArea,
  seedPersonInFamily,
  seedServantAssignment,
  seedUserAccount,
} from "../support/khen_etfi_seeds";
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

  beforeAll(async () => {
    restoreSecret = configureCoreEventsSecret();
    environment = await startKhenEtfiTestEnvironment();
    await ensureStudyYearsAndPersonTypesExist();
    botUid = (await khenEtfiBot()).uid;
  });

  afterAll(async () => {
    restoreSecret();
    await environment.restore();
  });

  afterEach(() => vi.restoreAllMocks());

  function pushEventOf(recipients: Record<string, unknown>): CoreEventEnvelope {
    return coreEventOf("push.send", {
      recipients,
      title: "طلبات ربط",
      body: "فيه طلب ربط جديد في فصلك",
      code: "coreLinkRequest",
      params: { cohort_id: "0193b1c2-80ca-7d35-8b9e-5ad84d826209", count: 3 },
    });
  }

  interface Recipient {
    uid: string;
    authId: string;
    token: string;
    installationId: string;
  }

  async function seedRecipientWithTargets({ approved = true } = {}): Promise<Recipient> {
    const { uid, authId } = await seedUserAccount({ approved });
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

  interface ServantFixture extends ServantAssignmentFixture {
    approved?: boolean;
    churchWideGrants?: string[];
    adminOn?: AdminOnFixture;
  }

  async function seedServantWithTargets(
    { approved = true, churchWideGrants = [], adminOn, ...assignment }: ServantFixture,
  ): Promise<Recipient> {
    const servant = await seedRecipientWithTargets({ approved });
    await linkPersonToUser(await seedPersonInFamily(), servant.uid);

    for (const grant of churchWideGrants) await grantPermission(servant.uid, grant);

    if (adminOn) await seedServantAssignment(servant.uid, adminOn, assignment);

    return servant;
  }

  async function seedServantsOfEveryKind(): Promise<Record<string, Recipient>> {
    const serviceId = await seedService();
    const groupId = await seedGroup(serviceId);
    const everything = { allowEdit: true, adminOnUsers: true };

    return {
      "service viewer": await seedServantWithTargets({ adminOn: { serviceId } }),
      "group editor": await seedServantWithTargets({ adminOn: { groupId }, allowEdit: true }),
      "service leader": await seedServantWithTargets({ adminOn: { serviceId }, ...everything }),
      "group leader": await seedServantWithTargets({ adminOn: { groupId }, ...everything }),
      "reader of all data": await seedServantWithTargets({ churchWideGrants: ["readAllData"] }),
      "writer of all data": await seedServantWithTargets({ churchWideGrants: ["readAllData", "writeAllData"] }),
      "priest": await seedServantWithTargets({
        churchWideGrants: ["readAllData", "writeAllData", "manageAllUsers"],
      }),
      "unapproved service leader": await seedServantWithTargets({ approved: false, adminOn: { serviceId }, ...everything }),
      "area servant": await seedServantWithTargets({ adminOn: { areaId: await seedArea() }, ...everything }),
    };
  }

  function namesOfServantsSentTo(messages: Message[], servants: Record<string, Recipient>): string[] {
    const sentTargets = new Set(
      messages.map((message) => ("fid" in message ? message.fid : (message as { token: string }).token)),
    );

    return Object.entries(servants)
      .filter(([, servant]) => sentTargets.has(servant.token) && sentTargets.has(servant.installationId))
      .map(([name]) => name)
      .sort();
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

  const SERVANTS_HOLDING_CORE_PERMISSION = {
    view: [
      "service viewer",
      "group editor",
      "service leader",
      "group leader",
      "reader of all data",
      "writer of all data",
      "priest",
    ],
    set_rule: ["group editor", "service leader", "group leader", "writer of all data", "priest"],
    follow_servants: ["service leader", "group leader", "priest"],
  };

  for (const [permission, holders] of Object.entries(SERVANTS_HOLDING_CORE_PERMISSION)) {
    it(`sends a push for recipients.permission ${permission} to the approved servants the Core gives ${permission}`, async () => {
      const servants = await seedServantsOfEveryKind();
      const fake = fakeSend();

      await receiveThenDeliver(pushEventOf({ permission }), fake.send);

      assert.deepEqual(namesOfServantsSentTo(fake.sent, servants), [...holders].sort());
    });
  }

  it("sends nothing for a recipients.permission that names a Church Admin permission", async () => {
    vi.spyOn(console, "warn").mockImplementation(() => undefined);
    const priest = await seedServantWithTargets({
      churchWideGrants: ["readAllData", "writeAllData", "manageAllUsers"],
    });
    const fake = fakeSend();

    for (const permission of ["approved", "manageAllUsers"]) {
      await receiveThenDeliver(pushEventOf({ permission }), fake.send);
    }

    assert.deepEqual(namesOfServantsSentTo(fake.sent, { priest }), []);
  });

  it("sends nothing to a user named by Firebase uid who is not approved", async () => {
    vi.spyOn(console, "warn").mockImplementation(() => undefined);
    const unapproved = await seedRecipientWithTargets({ approved: false });
    const fake = fakeSend();

    await receiveThenDeliver(pushEventOf({ uids: [unapproved.authId] }), fake.send);

    assert.deepEqual(fake.sent, []);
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
    vi.spyOn(console, "error").mockImplementation(() => undefined);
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
    vi.spyOn(console, "error").mockImplementation(() => undefined);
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
