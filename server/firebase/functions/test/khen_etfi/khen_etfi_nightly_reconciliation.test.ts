import assert from "node:assert/strict";
import { after, afterEach, before, beforeEach, describe, it, mock } from "node:test";
import { runKhenEtfiFirstSync } from "../../src/khen_etfi/application/run_khen_etfi_first_sync";
import {
  reconcileKhenEtfiKind,
} from "../../src/khen_etfi/application/reconcile_khen_etfi_kind";
import { runNightlyKhenEtfiReconciliation } from "../../src/khen_etfi/application/run_nightly_khen_etfi_reconciliation";
import { syncPersonToKhenEtfi } from "../../src/khen_etfi/application/sync_person_to_khen_etfi";
import { KhenEtfiCoreClient } from "../../src/khen_etfi/core/khen_etfi_core_client";
import { FakeKhenEtfiCore, startFakeKhenEtfiCore } from "../support/fake_khen_etfi_core";
import { SeededChurch, seedSmallChurch } from "../support/khen_etfi_church_seed";
import { clearKhenEtfiSyncState, seedPersonInFamily } from "../support/khen_etfi_seeds";
import { instant } from "../support/instant";
import {
  ensureStudyYearsAndPersonTypesExist,
  hardDeleteRow,
  runSql,
  seedGroup,
} from "../support/local_hasura";

const FIRST_SYNC_AT = instant("2026-12-01T01:00:00.000Z");
const TRIGGER_AT = instant("2026-12-01T10:00:00.000Z");
const CHANGED_AT = instant("2026-12-01T12:00:00.000Z");
const NIGHT_AT = instant("2026-12-02T01:00:00.000Z");

function personPath(personId: string): string {
  return `/v1/integration/people/${personId}`;
}

describe("runNightlyKhenEtfiReconciliation", () => {
  let core: FakeKhenEtfiCore;
  let client: KhenEtfiCoreClient;
  let church: SeededChurch;
  let groupToDeleteId: string;

  before(async () => {
    await ensureStudyYearsAndPersonTypesExist();
    await clearKhenEtfiSyncState();
    core = await startFakeKhenEtfiCore();
    client = new KhenEtfiCoreClient({ baseUrl: core.baseUrl, integrationKey: "the-integration-key" });
    church = await seedSmallChurch();
    groupToDeleteId = await seedGroup(church.serviceId);
    await runKhenEtfiFirstSync({ eventTime: FIRST_SYNC_AT, core: client });
  });

  after(() => core.close());

  beforeEach(() => {
    core.received.length = 0;
  });

  afterEach(() => mock.restoreAll());

  it("finds no difference right after a first sync, and sends no PUT on a quiet night", async () => {
    const report = await runNightlyKhenEtfiReconciliation({ eventTime: NIGHT_AT, core: client });

    assert.deepEqual(core.putPaths(), []);
    for (const { firstCheck, secondCheck } of Object.values(report)) {
      assert.deepEqual(firstCheck, { missing: [], stale: [], extra: [] });
      assert.deepEqual(secondCheck, { missing: [], stale: [], extra: [] });
    }
  });

  it("checks each kind twice with fresh run ids, the second time after the resend", async () => {
    await runNightlyKhenEtfiReconciliation({ eventTime: NIGHT_AT, core: client });

    const pages = core.reconcilePages().map((page) => page.body);
    const runIds = [...new Set(pages.map((page) => page.run_id))];
    const runs = runIds.map((runId) => pages.filter((page) => page.run_id === runId));
    assert.deepEqual(
      runs.map((run) => [run[0].kind, run[0].after_resend === true]),
      [
        ["cohort", false], ["cohort", true],
        ["person", false], ["person", true],
        ["user", false], ["user", true],
        ["assignment", false], ["assignment", true],
      ],
    );
    const reconciledUserRefs = pages.filter((page) => page.kind === "user")
      .flatMap((page) => page.items.map((item) => item.ref));
    assert.ok(reconciledUserRefs.includes(church.servant.authId));
    assert.ok([church.khenEtfiBotAuthId, church.maintenanceBotAuthId].every((authId) => !reconciledUserRefs.includes(authId)));
    for (const run of runs) {
      assert.ok(run.every((page) => page.kind === run[0].kind));
      assert.deepEqual(run.map((page) => page.last_page), run.map((_, index) => index === run.length - 1));
      assert.ok(run.slice(1).every((page) => page.after_resend === undefined));
    }
  });

  it("resends a record the Core never received, with the updated_at it was recorded with", async () => {
    const personId = await seedPersonInFamily({ studyYear: 4 });
    core.answerPathWith(personPath(personId), { status: 503 });
    await assert.rejects(syncPersonToKhenEtfi({ personId, eventTime: TRIGGER_AT, core: client }));
    core.answerPathWith(personPath(personId), null);
    const [lostPut] = core.bodiesPutTo(personPath(personId));
    core.received.length = 0;

    const { person } = await runNightlyKhenEtfiReconciliation({ eventTime: NIGHT_AT, core: client });

    assert.deepEqual(person.firstCheck.missing, [personId]);
    assert.deepEqual(core.bodiesPutTo(personPath(personId)), [lostPut]);
    assert.equal((lostPut as { updated_at: string }).updated_at, "2026-12-01T10:00:00.000Z");
    assert.deepEqual(person.secondCheck, { missing: [], stale: [], extra: [] });
  });

  it("resends a record the Core holds an older version of", async () => {
    const personId = await seedPersonInFamily({ studyYear: 4 });
    await syncPersonToKhenEtfi({ personId, eventTime: TRIGGER_AT, core: client });
    await runSql(`update public.persons set name = 'renamed' where id = '${personId}';`);
    core.answerPathWith(personPath(personId), { status: 503 });
    await assert.rejects(syncPersonToKhenEtfi({ personId, eventTime: CHANGED_AT, core: client }));
    core.answerPathWith(personPath(personId), null);
    core.received.length = 0;

    const { person } = await runNightlyKhenEtfiReconciliation({ eventTime: NIGHT_AT, core: client });

    assert.deepEqual(person.firstCheck.stale, [personId]);
    assert.deepEqual(
      core.bodiesPutTo(personPath(personId)).map((body) => {
        const { name, updated_at: updatedAt } = body as { name: string; updated_at: string };

        return { name, updatedAt };
      }),
      [{ name: "renamed", updatedAt: "2026-12-01T12:00:00.000Z" }],
    );
    assert.deepEqual(person.secondCheck, { missing: [], stale: [], extra: [] });
  });

  it("logs the refs the Core holds that Church Admin never sent", async () => {
    const strayRef = `stray-${church.memberId}`;
    await client.putRecord("people", strayRef, { name: "x", updated_at: "2026-11-01T00:00:00.000Z" });
    core.received.length = 0;
    const warnings = mock.method(console, "warn", () => undefined);

    const { person } = await runNightlyKhenEtfiReconciliation({ eventTime: NIGHT_AT, core: client });

    assert.deepEqual(person.firstCheck.extra, [strayRef]);
    assert.deepEqual(person.secondCheck.extra, [strayRef]);
    assert.match(JSON.stringify(warnings.mock.calls.map((call) => call.arguments)), new RegExp(strayRef));
    assert.ok(!core.putPaths().includes(personPath(strayRef)));
  });

  it("sends a record changed without its trigger, timed by the night's run", async () => {
    await runSql(`update public.groups set name = 'renamed group' where id = '${church.groupId}';`);

    const { cohort } = await runNightlyKhenEtfiReconciliation({ eventTime: NIGHT_AT, core: client });

    assert.deepEqual(core.bodiesPutTo(`/v1/integration/cohorts/grp:${church.groupId}`), [{
      name: "renamed group",
      kind: "group",
      parent_ref: null,
      study_year: null,
      updated_at: "2026-12-02T01:00:00.000Z",
    }]);
    assert.equal(cohort.refreshed.applied, 1);
    assert.deepEqual(cohort.firstCheck, { missing: [], stale: [], extra: [] });
  });

  it("sends a record gone without its trigger as deleted", async () => {
    await hardDeleteRow("public.groups", groupToDeleteId);

    await runNightlyKhenEtfiReconciliation({ eventTime: NIGHT_AT, core: client });

    assert.deepEqual(core.bodiesPutTo(`/v1/integration/cohorts/grp:${groupToDeleteId}`), [{
      name: `group ${groupToDeleteId}`,
      kind: "group",
      parent_ref: null,
      study_year: null,
      deleted: true,
      updated_at: "2026-12-02T01:00:00.000Z",
    }]);
  });

  it("starts a kind over once when the Core refuses a run, and gives up the second time", async () => {
    mock.method(console, "warn", () => undefined);
    core.answerNextRequestsWith({ status: 409, body: { error: "conflict" } });

    const reconciliation = await reconcileKhenEtfiKind("cohort", { core: client });

    assert.deepEqual(reconciliation.secondCheck, { missing: [], stale: [], extra: [] });
    assert.equal(core.reconcilePages()[0].answer.status, 409);
    assert.notEqual(core.reconcilePages()[1].body.run_id, core.reconcilePages()[0].body.run_id);

    core.answerNextRequestsWith(
      { status: 409, body: { error: "conflict" } },
      { status: 409, body: { error: "conflict" } },
    );
    await assert.rejects(reconcileKhenEtfiKind("cohort", { core: client }));
  });
});
