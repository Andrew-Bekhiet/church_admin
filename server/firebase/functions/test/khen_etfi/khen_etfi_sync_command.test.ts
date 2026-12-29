import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { DateTime } from "luxon";
import { afterEach, beforeEach, describe, it, vi } from "vitest";
import { KhenEtfiCallPacer } from "../../src/khen_etfi/data/khen_etfi_call_pacer";
import { KhenEtfiCoreClient } from "../../src/khen_etfi/data/khen_etfi_core_client";
import { runKhenEtfiSyncCommand } from "../../src/khen_etfi/khen_etfi_sync_command";
import { CAIRO_TIME_ZONE } from "../../src/platform/pure/cairo_time";
import {
  FakeKhenEtfiCore,
  coreErrorOf,
  personPath,
  startFakeKhenEtfiCore,
} from "../support/fake_khen_etfi_core";
import { recordSacramentDate } from "../support/khen_etfi_church_seed";
import {
  clearKhenEtfiSyncState,
  khenEtfiSyncStateRowCount,
  linkPersonToUser,
  revokeChurchWideGrantsOfEveryUser,
  seedPersonInFamily,
  seedUserAccount,
} from "../support/khen_etfi_seeds";
import { ensureStudyYearsAndPersonTypesExist } from "../support/local_hasura";

const CORE_ENVIRONMENT_NAMES = ["KHEN_ETFI_CORE_URL", "KHEN_ETFI_INTEGRATION_KEY"] as const;
const EXIT_OK = 0;
const EXIT_NOT_IN_SYNC = 1;
const EXIT_USAGE = 2;

function unpacedSingleAttempt(): { pacer: KhenEtfiCallPacer } {
  return { pacer: new KhenEtfiCallPacer({ callsPerMinute: 600_000, maxAttempts: 1 }) };
}

describe("runKhenEtfiSyncCommand", () => {
  const savedValues = CORE_ENVIRONMENT_NAMES.map((name) => process.env[name]);

  afterEach(() => {
    CORE_ENVIRONMENT_NAMES.forEach((name, index) => {
      const savedValue = savedValues[index];

      if (savedValue === undefined) {
        delete process.env[name];
      } else {
        process.env[name] = savedValue;
      }
    });
    vi.restoreAllMocks();
  });

  it("refuses to start until every variable it needs is set, naming the unset ones", async () => {
    const errors = vi.spyOn(console, "error").mockImplementation(() => undefined);
    process.env.KHEN_ETFI_CORE_URL = "http://127.0.0.1:9";
    delete process.env.KHEN_ETFI_INTEGRATION_KEY;

    const exitCode = await runKhenEtfiSyncCommand(["first-sync"]);

    assert.equal(exitCode, EXIT_USAGE);
    const errorText = JSON.stringify(errors.mock.calls);
    assert.match(errorText, /KHEN_ETFI_INTEGRATION_KEY/);
    assert.doesNotMatch(errorText, /KHEN_ETFI_CORE_URL|127\.0\.0\.1/);
  });

  it("stops before sending anything when the Core refuses the integration key", async ({ onTestFinished }) => {
    const core = startFakeKhenEtfiCore();
    onTestFinished(() => core.close());
    core.answerWith({ status: 401, body: coreErrorOf("unauthenticated", "The integration key is wrong") });
    process.env.KHEN_ETFI_CORE_URL = core.baseUrl;
    process.env.KHEN_ETFI_INTEGRATION_KEY = "a-wrong-key";

    await assert.rejects(runKhenEtfiSyncCommand(["first-sync"]), /401/);

    assert.deepEqual(core.received.map(({ method, path }) => `${method} ${path}`), [
      "GET /v1/integration/counts",
    ]);
  });

  it("refuses a command it does not know", async () => {
    vi.spyOn(console, "error").mockImplementation(() => undefined);

    assert.equal(await runKhenEtfiSyncCommand(["sync-everything"]), EXIT_USAGE);
  });

  describe("against a Core that holds nothing yet", () => {
    let core: FakeKhenEtfiCore;

    beforeEach(async () => {
      await ensureStudyYearsAndPersonTypesExist();
      await clearKhenEtfiSyncState();
      await revokeChurchWideGrantsOfEveryUser();
      core = startFakeKhenEtfiCore();
      process.env.KHEN_ETFI_CORE_URL = core.baseUrl;
      process.env.KHEN_ETFI_INTEGRATION_KEY = "the-integration-key";
      vi.spyOn(console, "log").mockImplementation(() => undefined);
    });

    afterEach(() => core.close());

    it("exits 0 once a first sync leaves the Core holding what we hold", async () => {
      await seedPersonInFamily({ studyYear: 4 });

      const exitCode = await runKhenEtfiSyncCommand(["first-sync"], unpacedSingleAttempt());

      assert.equal(exitCode, EXIT_OK);
      assert.ok(core.putPaths().length > 0);
    });

    it("exits 1 when the Core fails a record during a first sync", async ({ onTestFinished }) => {
      vi.spyOn(console, "error").mockImplementation(() => undefined);
      const personId = await seedPersonInFamily({ studyYear: 4 });
      core.answerPathWith(personPath(personId), { status: 503 });
      onTestFinished(() => core.answerPathWith(personPath(personId), null));

      const exitCode = await runKhenEtfiSyncCommand(["first-sync"], unpacedSingleAttempt());

      assert.equal(exitCode, EXIT_NOT_IN_SYNC);
    });

    it("exits 1 when Church Admin holds a record the first sync could not send", async ({ onTestFinished }) => {
      vi.spyOn(console, "error").mockImplementation(() => undefined);
      const userWithoutARef = await seedUserAccount({ approved: true, authId: `not a ref ${randomUUID()}` });
      const personId = await seedPersonInFamily();
      await linkPersonToUser(personId, userWithoutARef.uid);
      onTestFinished(() => linkPersonToUser(personId, null));

      const exitCode = await runKhenEtfiSyncCommand(["first-sync"], unpacedSingleAttempt());

      assert.equal(exitCode, EXIT_NOT_IN_SYNC);
    });

    it("sends and records nothing on a first sync dry run", async () => {
      const rowsBefore = await khenEtfiSyncStateRowCount();

      const exitCode = await runKhenEtfiSyncCommand(["first-sync", "--dry-run"], unpacedSingleAttempt());

      assert.equal(exitCode, EXIT_OK);
      assert.deepEqual(core.putPaths(), []);
      assert.equal(await khenEtfiSyncStateRowCount(), rowsBefore);
    });

    it("exits 0 from a reconcile in sync, and 1 while the Core keeps a ref we never sent", async () => {
      vi.spyOn(console, "warn").mockImplementation(() => undefined);
      await runKhenEtfiSyncCommand(["first-sync"], unpacedSingleAttempt());

      const inSyncExitCode = await runKhenEtfiSyncCommand(["reconcile"], unpacedSingleAttempt());
      await new KhenEtfiCoreClient({ baseUrl: core.baseUrl, integrationKey: "the-integration-key" })
        .putRecord("people", "stray-ref", { name: "x", updated_at: "2026-11-01T00:00:00.000Z" });
      const strayExitCode = await runKhenEtfiSyncCommand(["reconcile"], unpacedSingleAttempt());

      assert.deepEqual([inSyncExitCode, strayExitCode], [EXIT_OK, EXIT_NOT_IN_SYNC]);
    });

    it("exits 1 from a reconcile when the Core fails a sacrament date of the last 30 days", async ({ onTestFinished }) => {
      vi.spyOn(console, "error").mockImplementation(() => undefined);
      await runKhenEtfiSyncCommand(["first-sync"], unpacedSingleAttempt());
      const personId = await seedPersonInFamily({ studyYear: 4 });
      const yesterdayInCairo = DateTime.now().setZone(CAIRO_TIME_ZONE).minus({ days: 1 }).toISODate() as string;
      await recordSacramentDate(personId, { kind: "confession", date: yesterdayInCairo }, (await seedUserAccount()).uid);
      core.answerPathWith(`${personPath(personId)}/sacraments`, { status: 503 });
      onTestFinished(() => core.answerPathWith(`${personPath(personId)}/sacraments`, null));

      const exitCode = await runKhenEtfiSyncCommand(["reconcile"], unpacedSingleAttempt());

      assert.equal(exitCode, EXIT_NOT_IN_SYNC);
    });
  });
});
