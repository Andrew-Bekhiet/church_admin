import assert from "node:assert/strict";
import { createServer } from "node:net";
import { inspect } from "node:util";
import { after, afterEach, before, beforeEach, describe, it, mock } from "node:test";
import {
  ensureStudyYearsAndPersonTypesExist,
  seedFamily,
  seedPerson,
  tableRowOf,
} from "../support/local_hasura";
import {
  KhenEtfiTestEnvironment,
  hasuraEventOf,
  postToSyncToKhenEtfi,
  startKhenEtfiTestEnvironment,
} from "../support/khen_etfi_webhook";

const EVENT_CREATED_AT = "2026-11-21T09:00:00.123456";

async function closedLocalhostUrl(): Promise<string> {
  const server = createServer();

  await new Promise<void>((resolve) => server.listen(0, "127.0.0.1", resolve));
  const { port } = server.address() as { port: number };
  await new Promise((resolve) => server.close(resolve));

  return `http://127.0.0.1:${port}/v1/graphql`;
}

describe("syncToKhenEtfi", () => {
  let environment: KhenEtfiTestEnvironment;
  let personInsertEvent: unknown;

  before(async () => {
    environment = await startKhenEtfiTestEnvironment();
    await ensureStudyYearsAndPersonTypesExist();
  });

  after(() => environment.restore());

  beforeEach(async () => {
    environment.core.received.length = 0;
    environment.core.answerWith({ status: 200, body: { applied: true } });
    const personId = await seedPerson({ familyId: await seedFamily() });
    personInsertEvent = hasuraEventOf({
      qualifiedTable: "public.persons",
      op: "INSERT",
      newRow: await tableRowOf("public.persons", personId),
      createdAt: EVENT_CREATED_AT,
    });
  });

  afterEach(() => mock.restoreAll());

  it("answers 401 and sends nothing for a wrong secret", async () => {
    mock.method(console, "error", () => undefined);

    assert.equal(await postToSyncToKhenEtfi(personInsertEvent, "wrong-secret"), 401);
    assert.deepEqual(environment.core.received, []);
  });

  it("answers 401 and sends nothing when no secret is configured", async () => {
    mock.method(console, "error", () => undefined);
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
    mock.method(console, "error", () => undefined);

    assert.equal(await postToSyncToKhenEtfi({ event: { op: "INSERT" } }), 400);
  });

  it("answers 200 and sends nothing for a table it does not sync", async () => {
    mock.method(console, "warn", () => undefined);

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

  it("answers 503 so Hasura retries when the Core fails", async () => {
    mock.method(console, "error", () => undefined);
    environment.core.answerWith({ status: 500 });

    assert.equal(await postToSyncToKhenEtfi(personInsertEvent), 503);
  });

  it("answers 503 without logging the Hasura admin secret when Hasura cannot be reached", async () => {
    const logged = mock.method(console, "error", () => undefined);
    const hasuraServer = process.env.HASURA_SERVER;
    process.env.HASURA_SERVER = await closedLocalhostUrl();

    try {
      assert.equal(await postToSyncToKhenEtfi(personInsertEvent), 503);
    } finally {
      process.env.HASURA_SERVER = hasuraServer;
    }

    const logText = logged.mock.calls
      .map((call) => call.arguments.map((argument) => inspect(argument, { depth: 10 })).join(" "))
      .join("\n");
    assert.doesNotMatch(logText, new RegExp(process.env.HASURA_ADMIN_SECRET!));
  });

  it("answers 200 so Hasura does not retry when the Core refuses the record", async () => {
    mock.method(console, "error", () => undefined);
    environment.core.answerWith({
      status: 422,
      body: { error: "validation_failed", details: { fields: ["name"] } },
    });

    assert.equal(await postToSyncToKhenEtfi(personInsertEvent), 200);
  });
});
