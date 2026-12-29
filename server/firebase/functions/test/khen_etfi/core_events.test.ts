import assert from "node:assert/strict";
import { afterAll, afterEach, beforeAll, describe, it, vi } from "vitest";
import { ensureStudyYearsAndPersonTypesExist } from "../support/local_hasura";
import { seedPersonInFamily } from "../support/khen_etfi_seeds";
import {
  configureCoreEventsSecret,
  coreEventOf,
  postSignedCoreEvent,
  postToCoreEvents,
  sacramentDaysOf,
  signedRequestOf,
  storedCoreEventOf,
} from "../support/khen_etfi_core_events";

describe("coreEvents", () => {
  let restoreSecret: () => void;

  beforeAll(async () => {
    restoreSecret = configureCoreEventsSecret();
    await ensureStudyYearsAndPersonTypesExist();
  });

  afterAll(() => restoreSecret());

  afterEach(() => vi.restoreAllMocks());

  async function confessionEventOfNewPerson(date = "2026-11-20") {
    const personId = await seedPersonInFamily();
    const event = coreEventOf("sacrament.recorded", {
      person_ref: personId,
      kind: "confession",
      date,
    });

    return { personId, event };
  }

  it("answers 401 and records nothing for a message signed with another secret", async () => {
    vi.spyOn(console, "error").mockImplementation(() => undefined);
    const { personId, event } = await confessionEventOfNewPerson();

    const status = await postToCoreEvents(signedRequestOf(event, { secret: "another-secret" }));

    assert.equal(status, 401);
    assert.deepEqual(await sacramentDaysOf("history.confession_history", personId), []);
    assert.equal(await storedCoreEventOf(event.id), undefined);
  });

  it("answers 401 and records nothing for a message whose body changed after signing", async () => {
    vi.spyOn(console, "error").mockImplementation(() => undefined);
    const signedDate = "2026-11-20";
    const { personId, event } = await confessionEventOfNewPerson(signedDate);
    const request = signedRequestOf(event);
    request.rawBody = Buffer.from(request.rawBody.toString("utf8").replace(signedDate, "2026-11-21"));

    assert.equal(await postToCoreEvents(request), 401);
    assert.deepEqual(await sacramentDaysOf("history.confession_history", personId), []);
  });

  it("answers 401 and records nothing for a message sent more than 5 minutes ago", async () => {
    vi.spyOn(console, "error").mockImplementation(() => undefined);
    const { personId, event } = await confessionEventOfNewPerson();
    const sentAtSeconds = Math.floor(Date.now() / 1000) - 301;

    const status = await postToCoreEvents(signedRequestOf(event, { sentAtSeconds }));

    assert.equal(status, 401);
    assert.deepEqual(await sacramentDaysOf("history.confession_history", personId), []);
  });

  it("answers 401 to every message while the secret is not configured", async ({ onTestFinished }) => {
    vi.spyOn(console, "error").mockImplementation(() => undefined);
    onTestFinished(configureCoreEventsSecret(""));

    assert.equal(await postSignedCoreEvent(coreEventOf("ping")), 401);
  });

  it("answers 200 to a ping", async () => {
    assert.equal(await postSignedCoreEvent(coreEventOf("ping")), 200);
  });

  for (const type of ["person.linked", "person.unlinked", "level.up"]) {
    it(`answers 200 to ${type} and stores nothing`, async () => {
      const event = coreEventOf(type, { person_ref: await seedPersonInFamily() });

      assert.equal(await postSignedCoreEvent(event), 200);
      assert.equal(await storedCoreEventOf(event.id), undefined);
    });
  }

  it("answers 400 to a signed body that is not a message envelope", async () => {
    vi.spyOn(console, "error").mockImplementation(() => undefined);
    const malformed = { ...coreEventOf("ping"), occurred_at: "yesterday" };

    assert.equal(await postSignedCoreEvent(malformed), 400);
  });
});
