import assert from "node:assert/strict";
import { after, afterEach, before, describe, it, mock } from "node:test";
import {
  KhenEtfiFirstSyncReport,
  planKhenEtfiFirstSync,
  runKhenEtfiFirstSync,
} from "../../src/khen_etfi/application/run_khen_etfi_first_sync";
import { KhenEtfiCoreClient } from "../../src/khen_etfi/core/khen_etfi_core_client";
import { FakeKhenEtfiCore, startFakeKhenEtfiCore } from "../support/fake_khen_etfi_core";
import { MEMBER_PHONE, SeededChurch, seedSmallChurch } from "../support/khen_etfi_church_seed";
import { instant } from "../support/instant";
import {
  ensureStudyYearsAndPersonTypesExist,
} from "../support/local_hasura";
import {
  clearKhenEtfiSyncState,
  khenEtfiSyncStateRowCount,
  seedPersonInFamily,
} from "../support/khen_etfi_seeds";

const FIRST_RUN_AT = instant("2026-12-01T01:00:00.000Z");
const RERUN_AT = instant("2026-12-02T01:00:00.000Z");
const FIRST_RUN_UPDATED_AT = "2026-12-01T01:00:00.000Z";

const STEP_OF_PATH: [RegExp, string][] = [
  [/^\/v1\/integration\/cohorts\/svc:/, "services"],
  [/^\/v1\/integration\/cohorts\/grp:/, "groups"],
  [/^\/v1\/integration\/cohorts\/cls:/, "classes"],
  [/^\/v1\/integration\/people\/[^/]+$/, "persons"],
  [/^\/v1\/integration\/users\//, "users"],
  [/^\/v1\/integration\/assignments\/m:svc:/, "service memberships"],
  [/^\/v1\/integration\/assignments\/m:grp:/, "group memberships"],
  [/^\/v1\/integration\/assignments\/m:cls:/, "class memberships"],
  [/^\/v1\/integration\/assignments\/s:/, "servant assignments"],
  [/^\/v1\/integration\/people\/[^/]+\/sacraments$/, "sacrament dates"],
];

function stepsInOrderSent(paths: string[]): string[] {
  const steps = paths.map((path) => STEP_OF_PATH.find(([pattern]) => pattern.test(path))?.[1] ?? path);

  return steps.filter((step, index) => step !== steps[index - 1]);
}

describe("runKhenEtfiFirstSync", () => {
  let core: FakeKhenEtfiCore;
  let client: KhenEtfiCoreClient;
  let church: SeededChurch;
  let firstReport: KhenEtfiFirstSyncReport;
  let firstRunRequestCount: number;

  before(async () => {
    await ensureStudyYearsAndPersonTypesExist();
    await clearKhenEtfiSyncState();
    core = await startFakeKhenEtfiCore();
    client = new KhenEtfiCoreClient({ baseUrl: core.baseUrl, integrationKey: "the-integration-key" });
    church = await seedSmallChurch();
    firstReport = await runKhenEtfiFirstSync({ eventTime: FIRST_RUN_AT, core: client });
    firstRunRequestCount = core.received.length;
  });

  after(() => core.close());

  afterEach(() => mock.restoreAll());

  function firstRunPutPaths(): string[] {
    return core.received.slice(0, firstRunRequestCount)
      .filter((request) => request.method === "PUT")
      .map((request) => request.path);
  }

  it("sends cohorts, persons, users, memberships, servant assignments, then sacrament dates", () => {
    assert.deepEqual(stepsInOrderSent(firstRunPutPaths()), STEP_OF_PATH.map(([, step]) => step));
    assert.ok(firstRunPutPaths().includes(`/v1/integration/assignments/m:cls:${church.classId}:${church.memberId}`));
    assert.ok(firstRunPutPaths().includes(`/v1/integration/assignments/s:${church.servant.permissionId}`));
  });

  it("sends every record with the run's time as its updated_at", () => {
    const [member] = core.bodiesPutTo(`/v1/integration/people/${church.memberId}`) as {
      name: string;
      phones: unknown;
      updated_at: string;
    }[];

    assert.deepEqual(
      { name: member.name, phones: member.phones, updated_at: member.updated_at },
      {
        name: `person ${church.memberId}`,
        phones: { self: [MEMBER_PHONE], father: [], mother: [] },
        updated_at: FIRST_RUN_UPDATED_AT,
      },
    );
    assert.deepEqual(core.bodiesPutTo(`/v1/integration/users/${church.servant.authId}`), [
      { person_ref: church.servant.personId, state: "approved", updated_at: FIRST_RUN_UPDATED_AT },
    ]);
  });

  it("sends soft-deleted persons and classes as deleted, so the Core counts them", () => {
    const [deletedPerson] = core.bodiesPutTo(`/v1/integration/people/${church.deletedPersonId}`);
    const [deletedClass] = core.bodiesPutTo(`/v1/integration/cohorts/cls:${church.deletedClassId}`);

    assert.equal((deletedPerson as { deleted?: boolean }).deleted, true);
    assert.equal((deletedClass as { deleted?: boolean }).deleted, true);
  });

  it("leaves automated accounts out", () => {
    for (const authId of church.automatedAuthIds) {
      assert.ok(!firstRunPutPaths().includes(`/v1/integration/users/${authId}`));
    }
  });

  it("sends a person's confession and communion dates, but not those Khen Etfi recorded", () => {
    assert.deepEqual(core.bodiesPutTo(`/v1/integration/people/${church.memberId}/sacraments`), [{
      sacraments: [
        { kind: "confession", date: "2026-11-20" },
        { kind: "communion", date: "2026-11-22" },
      ],
    }]);
  });

  it("holds the same totals per kind as the Core counts, deleted records included", () => {
    for (const { ours, core: coreCount } of Object.values(firstReport.counts)) {
      assert.equal(ours, coreCount);
    }
    assert.ok(firstReport.counts.person.ours >= 3);
    assert.ok(firstReport.counts.assignment.ours >= 4);
    assert.equal(firstReport.outcomes.person.applied, firstReport.counts.person.ours);
    assert.equal(firstReport.outcomes.person.failed, 0);
  });

  it("changes nothing in the Core when run again", async () => {
    const rerunFrom = core.received.length;

    const rerunReport = await runKhenEtfiFirstSync({ eventTime: RERUN_AT, core: client });

    const rerunPuts = core.received.slice(rerunFrom).filter((request) => request.method === "PUT");
    assert.ok(rerunPuts.length >= firstRunPutPaths().length);
    for (const { path, answer } of rerunPuts) {
      const { applied, added } = answer.body as { applied?: boolean; added?: number };
      assert.ok(applied === false || added === 0, `${path} changed the Core`);
    }
    assert.deepEqual(
      core.bodiesPutTo(`/v1/integration/people/${church.memberId}`).map((body) => (body as { updated_at: string }).updated_at),
      [FIRST_RUN_UPDATED_AT, FIRST_RUN_UPDATED_AT],
    );
    assert.equal(rerunReport.outcomes.person.applied, 0);
    assert.equal(rerunReport.outcomes.sacraments.applied, 0);
  });

  it("goes on with the other records when one fails, and logs no phone", async () => {
    const failingPersonId = await seedPersonInFamily({ studyYear: 4 });
    const loggedErrors = mock.method(console, "error", () => undefined);
    core.answerPathWith(`/v1/integration/people/${failingPersonId}`, { status: 503 });

    const report = await runKhenEtfiFirstSync({ eventTime: RERUN_AT, core: client });

    core.answerPathWith(`/v1/integration/people/${failingPersonId}`, null);
    assert.equal(report.outcomes.person.failed, 1);
    assert.ok(report.outcomes.person.not_applied >= 3);
    assert.ok(report.outcomes.sacraments.not_applied >= 1);
    const logText = JSON.stringify(loggedErrors.mock.calls.map((call) => call.arguments));
    assert.match(logText, new RegExp(failingPersonId));
    assert.ok(!logText.includes(MEMBER_PHONE.slice(1)));
  });

  it("only counts what it would send on a dry run, and neither sends nor records anything", async () => {
    const rowsBefore = await khenEtfiSyncStateRowCount();
    const dryRunFrom = core.received.length;

    const plan = await planKhenEtfiFirstSync({ core: client });

    assert.deepEqual(
      core.received.slice(dryRunFrom).map(({ method, path }) => `${method} ${path}`),
      ["GET /v1/integration/counts"],
    );
    assert.equal(await khenEtfiSyncStateRowCount(), rowsBefore);
    assert.deepEqual(plan.steps.map((step) => step.name), STEP_OF_PATH.map(([, step]) => step));
    assert.ok(plan.steps.every((step) => step.records >= 1));
  });
});
