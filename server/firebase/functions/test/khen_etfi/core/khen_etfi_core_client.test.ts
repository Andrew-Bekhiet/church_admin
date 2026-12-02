import assert from "node:assert/strict";
import { after, afterEach, before, describe, it, mock } from "node:test";
import { KhenEtfiCoreClient } from "../../../src/khen_etfi/core/khen_etfi_core_client";
import {
  FakeKhenEtfiCore,
  closedLocalhostUrl,
  startFakeKhenEtfiCore,
} from "../../support/fake_khen_etfi_core";

const INTEGRATION_KEY = "the-integration-key";
const PERSON_REF = "6f1c2a4e-0b7d-4c1e-9a55-3d2f7e8b9c01";
const PHONE = "+201012345678";
const person = { name: "مينا", phones: { self: [PHONE] }, updated_at: "2026-11-21T09:00:00.000Z" };

describe("KhenEtfiCoreClient", () => {
  let core: FakeKhenEtfiCore;
  let client: KhenEtfiCoreClient;

  before(async () => {
    core = await startFakeKhenEtfiCore();
    client = new KhenEtfiCoreClient({
      baseUrl: `${core.baseUrl}/`,
      integrationKey: INTEGRATION_KEY,
      timeoutMs: 200,
    });
  });

  after(() => core.close());

  afterEach(() => {
    core.received.length = 0;
    core.answerWith(null);
    mock.restoreAll();
  });

  it("puts the whole record under its collection and ref with the integration key", async () => {
    await client.putRecord("people", PERSON_REF, person);

    assert.deepEqual(
      core.received.map(({ method, path, headers, body }) => ({
        method,
        path,
        integrationKey: headers["x-integration-key"],
        contentType: headers["content-type"],
        body,
      })),
      [{
        method: "PUT",
        path: `/v1/integration/people/${PERSON_REF}`,
        integrationKey: INTEGRATION_KEY,
        contentType: "application/json",
        body: person,
      }],
    );
  });

  it("keeps the colons of a cohort ref in the path", async () => {
    await client.putRecord("cohorts", "svc:6f1c2a4e", {
      name: "خدمة ابتدائي",
      kind: "service",
      updated_at: "2026-11-21T09:00:00.000Z",
    });

    assert.deepEqual(core.received.map((request) => request.path), [
      "/v1/integration/cohorts/svc:6f1c2a4e",
    ]);
  });

  it("refuses to send a ref the Core would not accept", async () => {
    await assert.rejects(client.putRecord("people", "has space", {}), RangeError);
    assert.deepEqual(core.received, []);
  });

  for (const [status, code] of [[401, "unauthenticated"], [404, "not_found"]] as const) {
    it(`logs and does not retry when the Core answers ${status}`, async () => {
      const logged = mock.method(console, "error", () => undefined);
      core.answerWith({
        status,
        body: { error: { code, message: code, details: {} }, request_id: "req_1" },
      });

      await assert.doesNotReject(client.putRecord("people", PERSON_REF, person));

      const logText = JSON.stringify(logged.mock.calls.map((call) => call.arguments));
      for (const loggedDetail of [String(status), "people", PERSON_REF]) {
        assert.ok(logText.includes(loggedDetail), `the log names ${loggedDetail}`);
      }
      assert.doesNotMatch(logText, new RegExp(`${INTEGRATION_KEY}|\\${PHONE}`));
    });
  }

  it("logs the refused field and does not retry when the Core refuses a record", async () => {
    const logged = mock.method(console, "error", () => undefined);

    await assert.doesNotReject(
      client.putRecord("people", PERSON_REF, { ...person, study_year: -1 }),
    );

    const logText = JSON.stringify(logged.mock.calls.map((call) => call.arguments));
    for (const loggedDetail of ["422", "people", PERSON_REF, "study_year"]) {
      assert.ok(logText.includes(loggedDetail), `the log names ${loggedDetail}`);
    }
    assert.doesNotMatch(logText, new RegExp(`${INTEGRATION_KEY}|\\${PHONE}`));
  });

  for (const status of [429, 500, 503]) {
    it(`throws so Hasura retries when the Core answers ${status}`, async () => {
      core.answerWith({ status });

      await assert.rejects(client.putRecord("people", PERSON_REF, person));
    });
  }

  it("throws so Hasura retries when the Core does not answer in time", async () => {
    core.answerWith({ status: 200, delayMs: 1000 });

    await assert.rejects(client.putRecord("people", PERSON_REF, person));
  });

  it("throws so Hasura retries when the Core cannot be reached", async () => {
    const unreachable = new KhenEtfiCoreClient({
      baseUrl: await closedLocalhostUrl(),
      integrationKey: INTEGRATION_KEY,
    });

    await assert.rejects(unreachable.putRecord("people", PERSON_REF, person));
  });
  describe("putSacraments", () => {
    const sacraments = [{ kind: "confession" as const, date: "2026-11-20" }];

    it("puts the dates under the person with the integration key", async () => {
      await client.putSacraments(PERSON_REF, sacraments);

      assert.deepEqual(
        core.received.map(({ method, path, headers, body }) => ({
          method,
          path,
          integrationKey: headers["x-integration-key"],
          body,
        })),
        [{
          method: "PUT",
          path: `/v1/integration/people/${PERSON_REF}/sacraments`,
          integrationKey: INTEGRATION_KEY,
          body: { sacraments },
        }],
      );
    });

    it("logs and does not throw when the Core refuses the dates", async () => {
      const logged = mock.method(console, "error", () => undefined);
      core.answerWith({ status: 422, body: { details: { fields: ["date"] } } });

      await assert.doesNotReject(client.putSacraments(PERSON_REF, sacraments));

      const logText = JSON.stringify(logged.mock.calls.map((call) => call.arguments));
      for (const loggedDetail of ["422", "people/sacraments", PERSON_REF, "date"]) {
        assert.ok(logText.includes(loggedDetail), `the log names ${loggedDetail}`);
      }
      assert.doesNotMatch(logText, new RegExp(INTEGRATION_KEY));
    });

    it("throws so Hasura retries when the Core fails", async () => {
      core.answerWith({ status: 503 });

      await assert.rejects(client.putSacraments(PERSON_REF, sacraments));
    });
  });
});
