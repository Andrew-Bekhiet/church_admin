import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { afterAll, afterEach, beforeAll, beforeEach, describe, it, vi } from "vitest";
import {
  planKhenEtfiFirstSync,
  runKhenEtfiFirstSync,
} from "../../src/khen_etfi/application/run_khen_etfi_first_sync";
import {
  reconcileKhenEtfiKind,
} from "../../src/khen_etfi/application/reconcile_khen_etfi_kind";
import {
  runNightlyKhenEtfiHousekeeping,
  runNightlyKhenEtfiReconciliation,
  runNightlyKhenEtfiReconciliationOf,
} from "../../src/khen_etfi/application/run_nightly_khen_etfi_reconciliation";
import { syncPersonToKhenEtfi } from "../../src/khen_etfi/application/sync_person_to_khen_etfi";
import { KhenEtfiCoreClient } from "../../src/khen_etfi/core/khen_etfi_core_client";
import {
  FakeKhenEtfiCore,
  coreErrorOf,
  personPath,
  startFakeKhenEtfiCore,
} from "../support/fake_khen_etfi_core";
import {
  configureCoreEventsSecret,
  coreEventOf,
  postSignedCoreEvent,
  sacramentDaysOf,
  storedCoreEventOf,
} from "../support/khen_etfi_core_events";
import { SeededChurch, recordSacramentDate, seedSmallChurch } from "../support/khen_etfi_church_seed";
import {
  addPersonToService,
  clearKhenEtfiSyncState,
  khenEtfiBot,
  linkPersonToUser,
  revokeChurchWideGrantsOfEveryUser,
  revokePermission,
  seedPersonInFamily,
  seedServantAssignment,
  seedUserAccount,
} from "../support/khen_etfi_seeds";
import { instant } from "../support/instant";
import {
  ensureStudyYearsAndPersonTypesExist,
  hardDeleteRow,
  runSql,
  seedGroup,
  sqlText,
} from "../support/local_hasura";

const FIRST_SYNC_AT = instant("2026-12-01T01:00:00.000Z");
const TRIGGER_AT = instant("2026-12-01T10:00:00.000Z");
const CHANGED_AT = instant("2026-12-01T12:00:00.000Z");
const NIGHT_AT = instant("2026-12-02T01:00:00.000Z");
const NEXT_NIGHT_AT = instant("2026-12-03T01:00:00.000Z");
const NO_DIFFERENCES = { missing: [], stale: [], extra: [] };
const TIMEOUT_SECONDS = 1800;

function isSacramentsPath(path: string): boolean {
  return path.endsWith("/sacraments");
}

async function startCoreWithAFirstSyncedChurch(): Promise<{
  core: FakeKhenEtfiCore;
  client: KhenEtfiCoreClient;
  church: SeededChurch;
}> {
  await ensureStudyYearsAndPersonTypesExist();
  await clearKhenEtfiSyncState();
  await revokeChurchWideGrantsOfEveryUser();
  const core = await startFakeKhenEtfiCore();
  const client = new KhenEtfiCoreClient({ baseUrl: core.baseUrl, integrationKey: "the-integration-key" });
  const church = await seedSmallChurch();
  await runKhenEtfiFirstSync({ eventTime: FIRST_SYNC_AT, core: client });
  core.received.length = 0;

  return { core, client, church };
}

describe("runNightlyKhenEtfiReconciliation on a quiet night after a first sync", () => {
  let core: FakeKhenEtfiCore;
  let client: KhenEtfiCoreClient;
  let church: SeededChurch;

  beforeAll(async () => {
    ({ core, client, church } = await startCoreWithAFirstSyncedChurch());
  });

  afterAll(() => core.close());

  beforeEach(() => {
    core.received.length = 0;
  });

  it("finds no difference, sends no record, and adds no sacrament date to the Core", async () => {
    const report = await runNightlyKhenEtfiReconciliation({ eventTime: NIGHT_AT, core: client });

    const sacramentPuts = core.received.filter(({ method, path }) => method === "PUT" && isSacramentsPath(path));
    assert.deepEqual(core.putPaths().filter((path) => !isSacramentsPath(path)), []);
    assert.ok(sacramentPuts.some(({ path }) => path === `${personPath(church.memberId)}/sacraments`));
    assert.ok(sacramentPuts.every(({ answer }) => (answer.body as { added: number }).added === 0));
    assert.equal(report.sacramentDates.applied, 0);
    for (const { firstCheck, secondCheck } of Object.values(report.kinds)) {
      assert.deepEqual(firstCheck, NO_DIFFERENCES);
      assert.deepEqual(secondCheck, NO_DIFFERENCES);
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
    assert.ok(!reconciledUserRefs.includes(church.khenEtfiBotAuthId));
    assert.ok(!reconciledUserRefs.includes(church.maintenanceBotAuthId));
    for (const run of runs) {
      assert.ok(run.every((page) => page.kind === run[0].kind));
    }
  });
});

describe("the nightly Khen Etfi reconciliation after changes", () => {
  let core: FakeKhenEtfiCore;
  let client: KhenEtfiCoreClient;
  let church: SeededChurch;
  const tonight = (eventTime: typeof NIGHT_AT) => ({ eventTime, core: client, timeoutSeconds: TIMEOUT_SECONDS });

  beforeAll(async () => {
    ({ core, client, church } = await startCoreWithAFirstSyncedChurch());
  });

  afterAll(() => core.close());

  beforeEach(() => {
    core.received.length = 0;
  });

  afterEach(() => vi.restoreAllMocks());

  it("resends a record the Core never received, with the updated_at it was recorded with", async () => {
    const personId = await seedPersonInFamily({ studyYear: 4 });
    core.answerPathWith(personPath(personId), { status: 503 });
    await assert.rejects(syncPersonToKhenEtfi({ personId, eventTime: TRIGGER_AT, core: client }));
    core.answerPathWith(personPath(personId), null);
    const lostPut = core.received
      .find(({ method, path }) => method === "PUT" && path === personPath(personId))?.body;
    core.received.length = 0;

    const person = await runNightlyKhenEtfiReconciliationOf("person", tonight(NIGHT_AT));

    assert.deepEqual(person.firstCheck.missing, [personId]);
    assert.deepEqual(core.acceptedBodiesPutTo(personPath(personId)), [lostPut]);
    assert.equal((lostPut as { updated_at: string }).updated_at, "2026-12-01T10:00:00.000Z");
    assert.deepEqual(person.secondCheck, NO_DIFFERENCES);
  });

  it("resends a record the Core holds an older version of", async () => {
    const personId = await seedPersonInFamily({ studyYear: 4 });
    await syncPersonToKhenEtfi({ personId, eventTime: TRIGGER_AT, core: client });
    await runSql(`update public.persons set name = 'renamed' where id = '${personId}';`);
    core.answerPathWith(personPath(personId), { status: 503 });
    await assert.rejects(syncPersonToKhenEtfi({ personId, eventTime: CHANGED_AT, core: client }));
    core.answerPathWith(personPath(personId), null);
    core.received.length = 0;

    const person = await runNightlyKhenEtfiReconciliationOf("person", tonight(NIGHT_AT));

    assert.deepEqual(person.firstCheck.stale, [personId]);
    assert.deepEqual(
      core.acceptedBodiesPutTo(personPath(personId)).map((body) => {
        const { name, updated_at: updatedAt } = body as { name: string; updated_at: string };

        return { name, updatedAt };
      }),
      [{ name: "renamed", updatedAt: "2026-12-01T12:00:00.000Z" }],
    );
    assert.deepEqual(person.secondCheck, NO_DIFFERENCES);
  });

  it("does not fail a kind's nights over a record the Core refuses each time, and warns with its ref", async ({ onTestFinished }) => {
    vi.spyOn(console, "error").mockImplementation(() => undefined);
    const warnings = vi.spyOn(console, "warn").mockImplementation(() => undefined);
    const personId = await seedPersonInFamily({ studyYear: 4 });
    core.answerPathWith(personPath(personId), {
      status: 422,
      body: coreErrorOf("validation_failed", "A field is invalid", {
        fields: [{ field: "name", problems: ["name is not allowed"] }],
      }),
    });
    onTestFinished(async () => {
      core.answerPathWith(personPath(personId), null);
      await syncPersonToKhenEtfi({ personId, eventTime: TRIGGER_AT, core: client });
    });
    await syncPersonToKhenEtfi({ personId, eventTime: TRIGGER_AT, core: client });
    await runNightlyKhenEtfiReconciliationOf("person", tonight(NIGHT_AT));
    warnings.mockClear();

    const person = await runNightlyKhenEtfiReconciliationOf("person", tonight(NEXT_NIGHT_AT));

    assert.deepEqual(person.secondCheck.missing, [personId]);
    assert.match(
      JSON.stringify(warnings.mock.calls),
      new RegExp(`refused.*"kind":"person","refused":\\{"count":1,"firstRefs":\\["${personId}"\\]\\}`),
    );
  });

  it("fails a kind's night at error level while the Core keeps refs never sent, logging 50 of them", async ({ onTestFinished }) => {
    const strayRefs = Array.from({ length: 51 }, (_, index) => `stray-${index}-${church.memberId}`);
    for (const ref of strayRefs) {
      await client.putRecord("people", ref, { name: "x", updated_at: "2026-11-01T00:00:00.000Z" });
    }
    onTestFinished(() => core.forgetRecords("people", strayRefs));
    core.received.length = 0;
    const warnings = vi.spyOn(console, "warn").mockImplementation(() => undefined);
    const errors = vi.spyOn(console, "error").mockImplementation(() => undefined);

    await assert.rejects(runNightlyKhenEtfiReconciliationOf("person", tonight(NIGHT_AT)), /person/);

    const loggedText = (logged: typeof warnings) => JSON.stringify(logged.mock.calls);
    for (const logText of [loggedText(warnings), loggedText(errors)]) {
      assert.equal(strayRefs.filter((ref) => logText.includes(`"${ref}"`)).length, 50);
      assert.match(logText, /\b51\b/);
    }
    assert.ok(!core.putPaths().some((path) => path.includes("stray-")));
  });

  it("sends a record changed without its trigger, timed by the night's run", async () => {
    await runSql(`update public.groups set name = 'renamed group' where id = '${church.groupId}';`);

    const cohort = await runNightlyKhenEtfiReconciliationOf("cohort", tonight(NIGHT_AT));

    assert.deepEqual(core.acceptedBodiesPutTo(`/v1/integration/cohorts/grp:${church.groupId}`), [{
      name: "renamed group",
      kind: "group",
      parent_ref: null,
      study_year: null,
      updated_at: "2026-12-02T01:00:00.000Z",
    }]);
    assert.equal(cohort.refreshed.applied, 1);
    assert.deepEqual(cohort.firstCheck, NO_DIFFERENCES);
  });

  it("sends a record gone without its trigger as deleted", async () => {
    const groupId = await seedGroup(church.serviceId);
    await runNightlyKhenEtfiReconciliationOf("cohort", tonight(NIGHT_AT));
    await hardDeleteRow("public.groups", groupId);
    core.received.length = 0;

    await runNightlyKhenEtfiReconciliationOf("cohort", tonight(NEXT_NIGHT_AT));

    assert.deepEqual(core.acceptedBodiesPutTo(`/v1/integration/cohorts/grp:${groupId}`), [{
      name: `group ${groupId}`,
      kind: "group",
      parent_ref: null,
      study_year: null,
      deleted: true,
      updated_at: "2026-12-03T01:00:00.000Z",
    }]);
  });

  it("stops refreshing a record gone from Church Admin once the Core holds it as deleted", async () => {
    const groupsToRefresh = async () =>
      (await planKhenEtfiFirstSync({ core: client })).steps.find(({ name }) => name === "groups")?.records;
    const groupId = await seedGroup(church.serviceId);
    await runNightlyKhenEtfiReconciliationOf("cohort", tonight(NIGHT_AT));
    await hardDeleteRow("public.groups", groupId);
    const groupsToRefreshBeforeSendingItDeleted = await groupsToRefresh();

    await runNightlyKhenEtfiReconciliationOf("cohort", tonight(NEXT_NIGHT_AT));

    assert.equal(await groupsToRefresh(), (groupsToRefreshBeforeSendingItDeleted as number) - 1);
  });

  it("sends a membership, a servant assignment and a user's link gone without their triggers", async () => {
    const memberId = await seedPersonInFamily({ studyYear: 4 });
    await addPersonToService(memberId, church.serviceId);
    const servant = await seedUserAccount({ approved: true });
    const servantPersonId = await seedPersonInFamily();
    await linkPersonToUser(servantPersonId, servant.uid);
    const permissionId = await seedServantAssignment(servant.uid, { serviceId: church.serviceId });
    await runNightlyKhenEtfiReconciliation({ eventTime: NIGHT_AT, core: client });
    await runSql(
      `delete from public.persons_services where person_id = '${memberId}';
       delete from auth.users_admin_on where permission_id = '${permissionId}';`,
    );
    await linkPersonToUser(servantPersonId, null);
    core.received.length = 0;

    await runNightlyKhenEtfiReconciliation({ eventTime: NEXT_NIGHT_AT, core: client });

    const lastBodyPutTo = (path: string) => core.acceptedBodiesPutTo(path).slice(-1)[0] as Record<string, unknown>;
    const membership = lastBodyPutTo(`/v1/integration/assignments/m:svc:${church.serviceId}:${memberId}`);
    const assignment = lastBodyPutTo(`/v1/integration/assignments/s:${permissionId}`);
    assert.deepEqual(
      { deleted: membership.deleted, updatedAt: membership.updated_at },
      { deleted: true, updatedAt: "2026-12-03T01:00:00.000Z" },
    );
    assert.deepEqual(
      { deleted: assignment.deleted, updatedAt: assignment.updated_at },
      { deleted: true, updatedAt: "2026-12-03T01:00:00.000Z" },
    );
    assert.deepEqual(lastBodyPutTo(`/v1/integration/users/${servant.authId}`), {
      person_ref: servantPersonId,
      state: "disabled",
      updated_at: "2026-12-03T01:00:00.000Z",
    });
  });

  it("sends church-wide assignments changed by grants revoked without their triggers", async () => {
    await revokePermission(church.churchWideViewer.uid, "readAllData");
    await revokePermission(church.priest.uid, "manageAllUsers");

    await runNightlyKhenEtfiReconciliationOf("assignment", tonight(NIGHT_AT));

    const lastBodyPutTo = (ref: string) =>
      core.acceptedBodiesPutTo(`/v1/integration/assignments/${ref}`).slice(-1)[0] as Record<string, unknown>;
    const viewerAssignment = lastBodyPutTo(`cw:${church.churchWideViewer.uid}:svc:${church.serviceId}`);
    assert.deepEqual(
      { deleted: viewerAssignment.deleted, updatedAt: viewerAssignment.updated_at },
      { deleted: true, updatedAt: "2026-12-02T01:00:00.000Z" },
    );
    assert.deepEqual(lastBodyPutTo(`p:${church.priest.uid}`), {
      kind: "priest",
      person_ref: church.priest.personId,
      deleted: true,
      updated_at: "2026-12-02T01:00:00.000Z",
    });
    assert.deepEqual(lastBodyPutTo(`cw:${church.priest.uid}:grp:${church.groupId}`), {
      kind: "servant",
      person_ref: church.priest.personId,
      cohort_ref: `grp:${church.groupId}`,
      scope: { gender: null, study_year: null },
      permissions: ["view", "set_rule"],
      updated_at: "2026-12-02T01:00:00.000Z",
    });
  });

  it("goes on with the other kinds when one fails, then fails the night naming it", async ({ onTestFinished }) => {
    vi.spyOn(console, "error").mockImplementation(() => undefined);
    core.answerReconcilePagesOfKindWith("user", { status: 503 });
    onTestFinished(() => core.answerReconcilePagesOfKindWith("user", null));

    await assert.rejects(
      runNightlyKhenEtfiReconciliation({ eventTime: NIGHT_AT, core: client }),
      /failed for user$/,
    );

    const answeredRuns = new Set(
      core.reconcilePages()
        .filter((page) => page.answer.status === 200)
        .map((page) => `${page.body.kind} ${page.body.after_resend === true ? "second" : "first"}`),
    );
    assert.deepEqual([...answeredRuns], [
      "cohort first", "cohort second",
      "person first", "person second",
      "assignment first", "assignment second",
    ]);
    assert.ok(core.putPaths().includes(`${personPath(church.memberId)}/sacraments`));
  });

  it("fails a kind's night once it is reconciled when a record could not be refreshed", async () => {
    vi.spyOn(console, "error").mockImplementation(() => undefined);
    const groupId = await seedGroup(church.serviceId);
    const groupPath = `/v1/integration/cohorts/grp:${groupId}`;
    await runNightlyKhenEtfiReconciliationOf("cohort", tonight(NIGHT_AT));
    await runSql(`update public.groups set name = 'renamed group' where id = '${groupId}';`);
    core.received.length = 0;
    core.answerNextRequestsWith({ status: 503 });

    await assert.rejects(
      runNightlyKhenEtfiReconciliationOf("cohort", tonight(NEXT_NIGHT_AT)),
      /Failed to refresh cohort records .*: 1 failed/,
    );

    assert.deepEqual(
      core.received
        .filter(({ method, path }) => method === "PUT" && path === groupPath)
        .map(({ body, answer }) => ({ name: (body as { name: string }).name, status: answer.status })),
      [{ name: "renamed group", status: 503 }, { name: "renamed group", status: 200 }],
    );
  });

  it("resends the sacrament dates of the last 30 days in Cairo, but not those Khen Etfi recorded", async () => {
    const nightStillYesterdayInUtc = instant("2026-12-02T01:30:00.000+02:00");
    const personId = await seedPersonInFamily();
    const recorded30DaysBefore = { kind: "confession", date: "2026-11-02" } as const;
    const recorded31DaysBefore = { kind: "communion", date: "2026-11-01" } as const;
    const recordedByKhenEtfi = { kind: "confession", date: "2026-11-30" } as const;
    await recordSacramentDate(personId, recorded30DaysBefore, church.servant.uid);
    await recordSacramentDate(personId, recorded31DaysBefore, church.servant.uid);
    await recordSacramentDate(personId, recordedByKhenEtfi, (await khenEtfiBot()).uid);

    const { sacramentDates } = await runNightlyKhenEtfiHousekeeping({
      eventTime: nightStillYesterdayInUtc,
      core: client,
      timeoutSeconds: TIMEOUT_SECONDS,
    });

    assert.deepEqual(core.acceptedBodiesPutTo(`${personPath(personId)}/sacraments`), [
      { sacraments: [recorded30DaysBefore] },
    ]);
    assert.equal(sacramentDates.applied, 1);
  });

  it("forgets Khen Etfi messages received over 30 days before the night, and still knows later ones", async ({ onTestFinished }) => {
    onTestFinished(configureCoreEventsSecret());
    const personId = await seedPersonInFamily();
    const laterEvent = coreEventOf("sacrament.recorded", { person_ref: personId, kind: "confession", date: "2026-11-20" });
    assert.equal(await postSignedCoreEvent(laterEvent), 200);
    const receivedDaysBeforeNight = (days: number) => sqlText(NIGHT_AT.minus({ days }).toISO());
    const [oldAppliedEventId, oldUnappliedEventId] = [`evt_${randomUUID()}`, `evt_${randomUUID()}`];
    await runSql(
      `update integration.khen_etfi_core_events set received_at = ${receivedDaysBeforeNight(29)}
       where id = ${sqlText(laterEvent.id)};
       insert into integration.khen_etfi_core_events (id, type, occurred_at, data, received_at, applied_at) values
       (${sqlText(oldAppliedEventId)}, 'sacrament.recorded', '2026-10-31T10:00:00Z', '{}',
        ${receivedDaysBeforeNight(31)}, '2026-10-31T10:00:01Z'),
       (${sqlText(oldUnappliedEventId)}, 'person.update_requested', '2026-10-31T10:00:00Z', '{}',
        ${receivedDaysBeforeNight(31)}, null);`,
    );

    await runNightlyKhenEtfiHousekeeping({ eventTime: NIGHT_AT, core: client, timeoutSeconds: TIMEOUT_SECONDS });

    assert.equal(await storedCoreEventOf(oldAppliedEventId), undefined);
    assert.equal(await storedCoreEventOf(oldUnappliedEventId), undefined);
    await runSql(`delete from history.confession_history where person_id = '${personId}';`);
    assert.equal(await postSignedCoreEvent(laterEvent), 200);
    assert.deepEqual(await sacramentDaysOf("history.confession_history", personId), []);
  });

  it("forgets the push of a Khen Etfi message received over 30 days before the night", async () => {
    const oldPushEventId = `evt_${randomUUID()}`;
    await runSql(
      `insert into integration.khen_etfi_core_events (id, type, occurred_at, data, received_at) values
       (${sqlText(oldPushEventId)}, 'push.send', '2026-10-31T10:00:00Z', '{}',
        ${sqlText(NIGHT_AT.minus({ days: 31 }).toISO() as string)});
       insert into integration.khen_etfi_pushes (id, recipients, title, body, code, params, sent_at) values
       (${sqlText(oldPushEventId)}, '{}', 'title', 'body', 'code', '{}', '2026-10-31T10:00:02Z');`,
    );

    await runNightlyKhenEtfiHousekeeping({ eventTime: NIGHT_AT, core: client, timeoutSeconds: TIMEOUT_SECONDS });

    assert.deepEqual(
      await runSql(`select id from integration.khen_etfi_pushes where id = ${sqlText(oldPushEventId)};`),
      [],
    );
  });

  it("fails the housekeeping once done when a person's sacrament dates could not be resent", async ({ onTestFinished }) => {
    vi.spyOn(console, "error").mockImplementation(() => undefined);
    const failingPersonId = await seedPersonInFamily();
    const otherPersonId = await seedPersonInFamily();
    const recordedLastWeek = { kind: "confession", date: "2026-11-25" } as const;
    await recordSacramentDate(failingPersonId, recordedLastWeek, church.servant.uid);
    await recordSacramentDate(otherPersonId, recordedLastWeek, church.servant.uid);
    core.answerPathWith(`${personPath(failingPersonId)}/sacraments`, { status: 503 });
    onTestFinished(() => core.answerPathWith(`${personPath(failingPersonId)}/sacraments`, null));

    await assert.rejects(
      runNightlyKhenEtfiHousekeeping({ eventTime: NIGHT_AT, core: client, timeoutSeconds: TIMEOUT_SECONDS }),
      /Failed to resend persons' sacrament dates .*: 1 failed/,
    );

    assert.deepEqual(core.acceptedBodiesPutTo(`${personPath(otherPersonId)}/sacraments`), [
      { sacraments: [recordedLastWeek] },
    ]);
  });

  it("warns when a kind's night takes over 70% of its timeout, and not before", async () => {
    const warnings = vi.spyOn(console, "warn").mockImplementation(() => undefined);
    const nightTakingSeconds = (seconds: number) => {
      const clockReadingsMs = [0, seconds * 1000];

      return { ...tonight(NIGHT_AT), now: () => clockReadingsMs.shift() as number };
    };

    await runNightlyKhenEtfiReconciliationOf("cohort", nightTakingSeconds(1259));
    const warningsUnder70Percent = warnings.mock.calls.length;
    await runNightlyKhenEtfiReconciliationOf("cohort", nightTakingSeconds(1261));

    assert.equal(warningsUnder70Percent, 0);
    assert.match(
      JSON.stringify(warnings.mock.calls),
      /"step":"cohort".*"seconds":1261.*"timeoutSeconds":1800/,
    );
  });

  it("starts a kind over once when the Core refuses a run, and gives up the second time", async () => {
    vi.spyOn(console, "warn").mockImplementation(() => undefined);
    core.answerNextRequestsWith({ status: 409, body: coreErrorOf("conflict", "The run is finished or of another kind") });

    const reconciliation = await reconcileKhenEtfiKind("cohort", { core: client });

    assert.deepEqual(reconciliation.secondCheck, NO_DIFFERENCES);
    const [refusedRunId, ...laterRunIds] = core.reconcilePages().map((page) => page.body.run_id);
    assert.ok(!laterRunIds.includes(refusedRunId));

    core.answerNextRequestsWith(
      { status: 409, body: coreErrorOf("conflict", "The run is finished or of another kind") },
      { status: 409, body: coreErrorOf("conflict", "The run is finished or of another kind") },
    );
    await assert.rejects(reconcileKhenEtfiKind("cohort", { core: client }));
  });
});
