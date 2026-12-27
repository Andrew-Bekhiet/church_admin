import assert from "node:assert/strict";
import { inspect } from "node:util";
import { afterAll, afterEach, beforeAll, beforeEach, describe, it, vi } from "vitest";
import {
  ensureStudyYearsAndPersonTypesExist,
  seedFamily,
  seedPerson,
} from "../support/local_hasura";
import {
  KhenEtfiTestEnvironment,
  hasuraEventOf,
  latestHasuraEventRecordedFor,
  postToSyncToKhenEtfi,
  startKhenEtfiTestEnvironment,
} from "../support/khen_etfi_webhook";
import { closedLocalhostUrl } from "../support/fake_khen_etfi_core";

const EVENT_CREATED_AT = "2026-11-21T09:00:00.123456";

describe("syncToKhenEtfi", () => {
  let environment: KhenEtfiTestEnvironment;
  let personInsertEvent: unknown;

  beforeAll(async () => {
    environment = await startKhenEtfiTestEnvironment();
    await ensureStudyYearsAndPersonTypesExist();
  });

  afterAll(() => environment.restore());

  beforeEach(async () => {
    environment.core.received.length = 0;
    environment.core.answerWith(null);
    const personId = await seedPerson({ familyId: await seedFamily() });
    personInsertEvent = await latestHasuraEventRecordedFor({
      qualifiedTable: "public.persons",
      op: "INSERT",
      rowId: personId,
      createdAt: EVENT_CREATED_AT,
    });
  });

  afterEach(() => vi.restoreAllMocks());

  it("answers 401 and sends nothing for a wrong secret", async () => {
    vi.spyOn(console, "error").mockImplementation(() => undefined);

    assert.equal(await postToSyncToKhenEtfi(personInsertEvent, "wrong-secret"), 401);
    assert.deepEqual(environment.core.received, []);
  });

  it("answers 401 and sends nothing when no secret is configured", async () => {
    vi.spyOn(console, "error").mockImplementation(() => undefined);
    const configuredSecret = process.env.KHEN_ETFI_SYNC_WEBHOOK_SECRET;
    process.env.KHEN_ETFI_SYNC_WEBHOOK_SECRET = "";

    try {
      assert.equal(await postToSyncToKhenEtfi(personInsertEvent, ""), 401);
    } finally {
      process.env.KHEN_ETFI_SYNC_WEBHOOK_SECRET = configuredSecret;
    }

    assert.deepEqual(environment.core.received, []);
  });

  it("answers 400 for a body that is not a Hasura event", async () => {
    vi.spyOn(console, "error").mockImplementation(() => undefined);

    assert.equal(await postToSyncToKhenEtfi({ event: { op: "INSERT" } }), 400);
  });

  it("answers 200 and sends nothing for a table it does not sync", async () => {
    vi.spyOn(console, "warn").mockImplementation(() => undefined);

    assert.equal(
      await postToSyncToKhenEtfi(hasuraEventOf({
        qualifiedTable: "public.stores",
        op: "INSERT",
        newRow: { id: "a" },
        createdAt: EVENT_CREATED_AT,
      })),
      200,
    );
    assert.deepEqual(environment.core.received, []);
  });

  it("resends the same updated_at when Hasura retries the event", async () => {
    await postToSyncToKhenEtfi(personInsertEvent);
    await postToSyncToKhenEtfi(personInsertEvent);

    const [firstBody, retriedBody] = environment.core.received.map((request) => request.body);
    assert.deepEqual(retriedBody, firstBody);
    assert.equal(
      (retriedBody as { updated_at: string }).updated_at,
      "2026-11-21T09:00:00.123Z",
    );
    assert.deepEqual(
      environment.core.received.map((request) => (request.answer.body as { applied: boolean }).applied),
      [true, false],
    );
  });

  it("answers 503 so Hasura retries when the Core fails", async () => {
    vi.spyOn(console, "error").mockImplementation(() => undefined);
    environment.core.answerWith({ status: 500 });

    assert.equal(await postToSyncToKhenEtfi(personInsertEvent), 503);
  });

  it("answers 503 without logging the Hasura admin secret when Hasura cannot be reached", async () => {
    const logged = vi.spyOn(console, "error").mockImplementation(() => undefined);
    const hasuraServer = process.env.HASURA_SERVER;
    process.env.HASURA_SERVER = `${await closedLocalhostUrl()}/v1/graphql`;

    try {
      assert.equal(await postToSyncToKhenEtfi(personInsertEvent), 503);
    } finally {
      process.env.HASURA_SERVER = hasuraServer;
    }

    const logText = logged.mock.calls
      .map((call) => call.map((argument) => inspect(argument, { depth: 10 })).join(" "))
      .join("\n");
    const adminSecret = process.env.HASURA_ADMIN_SECRET;
    assert.ok(adminSecret, "the test needs HASURA_ADMIN_SECRET to look for it in the log");
    assert.equal(logText.includes(adminSecret), false);
  });

  it("answers 200 so Hasura does not retry when the Core refuses the record", async () => {
    vi.spyOn(console, "error").mockImplementation(() => undefined);
    environment.core.answerWith({
      status: 422,
      body: {
        error: {
          code: "validation_failed",
          message: "A field is invalid",
          details: { fields: [{ field: "name", problems: ["name is required"] }] },
        },
        request_id: "req_1",
      },
    });

    assert.equal(await postToSyncToKhenEtfi(personInsertEvent), 200);
  });
});
