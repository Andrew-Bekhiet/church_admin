import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { afterAll, afterEach, beforeAll, describe, it, vi } from "vitest";
import {
  KhenEtfiFirstSyncReport,
  planKhenEtfiFirstSync,
  runKhenEtfiFirstSync,
} from "../../src/khen_etfi/application/run_khen_etfi_first_sync";
import {
  KHEN_ETFI_CORE_COLLECTION_OF_KIND,
  KhenEtfiCoreClient,
} from "../../src/khen_etfi/core/khen_etfi_core_client";
import { KHEN_ETFI_SYNC_KINDS } from "../../src/khen_etfi/domain/khen_etfi_record";
import { KhenEtfiSacramentDate } from "../../src/khen_etfi/domain/khen_etfi_sacrament";
import { FakeKhenEtfiCore, personPath, startFakeKhenEtfiCore } from "../support/fake_khen_etfi_core";
import { MEMBER_PHONE, SeededChurch, seedSmallChurch } from "../support/khen_etfi_church_seed";
import { instant } from "../support/instant";
import {
  ensureStudyYearsAndPersonTypesExist,
  seedOwnContact,
} from "../support/local_hasura";
import {
  clearKhenEtfiSyncState,
  grantPermission,
  khenEtfiSyncStateRowCount,
  linkPersonToUser,
  revokeChurchWideGrantsOfEveryUser,
  revokePermission,
  seedPersonInFamily,
  seedServantAssignment,
  seedUserAccount,
} from "../support/khen_etfi_seeds";

const FIRST_RUN_AT = instant("2026-12-01T01:00:00.000Z");
const RERUN_AT = instant("2026-12-02T01:00:00.000Z");
const SERVANT_UNAPPROVED_AT = instant("2026-12-03T01:00:00.000Z");
const WRITE_GRANT_DELETED_AT = instant("2026-12-04T01:00:00.000Z");
const FIRST_RUN_UPDATED_AT = "2026-12-01T01:00:00.000Z";
const FAILING_PERSON_PHONE = `+2011${String(Math.floor(Math.random() * 1e8)).padStart(8, "0")}`;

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
  [/^\/v1\/integration\/assignments\/(p|cw):/, "church-wide assignments"],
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

  beforeAll(async () => {
    await ensureStudyYearsAndPersonTypesExist();
    await clearKhenEtfiSyncState();
    await revokeChurchWideGrantsOfEveryUser();
    core = await startFakeKhenEtfiCore();
    client = new KhenEtfiCoreClient({ baseUrl: core.baseUrl, integrationKey: "the-integration-key" });
    church = await seedSmallChurch();
    firstReport = await runKhenEtfiFirstSync({ eventTime: FIRST_RUN_AT, core: client });
    firstRunRequestCount = core.received.length;
  });

  afterAll(() => core.close());

  afterEach(() => vi.restoreAllMocks());

  function firstRunPutPaths(): string[] {
    return core.received.slice(0, firstRunRequestCount)
      .filter((request) => request.method === "PUT")
      .map((request) => request.path);
  }

  function putsSince(requestIndex: number) {
    return core.received.slice(requestIndex).filter((request) => request.method === "PUT");
  }

  function refsPutInFirstRunTo(collection: string): Set<string> {
    return new Set(
      firstRunPutPaths()
        .map((path) => path.split("/"))
        .filter((parts) => parts.length === 5 && parts[3] === collection)
        .map((parts) => parts[4]),
    );
  }

  it("sends cohorts, persons, users, memberships, servant assignments, then sacrament dates", () => {
    assert.deepEqual(stepsInOrderSent(firstRunPutPaths()), STEP_OF_PATH.map(([, step]) => step));
    assert.ok(firstRunPutPaths().includes(`/v1/integration/assignments/m:cls:${church.classId}:${church.memberId}`));
    assert.ok(firstRunPutPaths().includes(`/v1/integration/assignments/s:${church.servant.permissionId}`));
  });

  it("sends the priest's role and church-wide viewers' assignments on every service and group", () => {
    const viewerRefPrefix = `/v1/integration/assignments/cw:${church.churchWideViewer.uid}`;

    assert.deepEqual(core.acceptedBodiesPutTo(`/v1/integration/assignments/p:${church.priest.uid}`), [
      { kind: "priest", person_ref: church.priest.personId, updated_at: FIRST_RUN_UPDATED_AT },
    ]);
    assert.ok(firstRunPutPaths().includes(`${viewerRefPrefix}:svc:${church.serviceId}`));
    assert.ok(firstRunPutPaths().includes(`${viewerRefPrefix}:grp:${church.groupId}`));
    assert.ok(!firstRunPutPaths().some((path) => path.startsWith(`/v1/integration/assignments/cw:${church.priest.uid}`)));
  });

  it("leaves out assignments of unapproved servants, of scopes the Core cannot hold, and of areas", () => {
    for (const permissionId of church.unsendablePermissionIds) {
      assert.ok(!firstRunPutPaths().includes(`/v1/integration/assignments/s:${permissionId}`), permissionId);
    }
  });

  it("sends every record with the run's time as its updated_at", () => {
    const [member] = core.acceptedBodiesPutTo(personPath(church.memberId)) as {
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
    assert.deepEqual(core.acceptedBodiesPutTo(`/v1/integration/users/${church.servant.authId}`), [
      { person_ref: church.servant.personId, state: "approved", updated_at: FIRST_RUN_UPDATED_AT },
    ]);
  });

  it("sends soft-deleted persons and classes as deleted, so the Core counts them", () => {
    const [deletedPerson] = core.acceptedBodiesPutTo(personPath(church.deletedPersonId));
    const [deletedClass] = core.acceptedBodiesPutTo(`/v1/integration/cohorts/cls:${church.deletedClassId}`);

    assert.equal((deletedPerson as { deleted?: boolean }).deleted, true);
    assert.equal((deletedClass as { deleted?: boolean }).deleted, true);
  });

  it("leaves the Khen Etfi bot and the maintenance bot out", () => {
    assert.ok(!firstRunPutPaths().includes(`/v1/integration/users/${church.khenEtfiBotAuthId}`));
    assert.ok(!firstRunPutPaths().includes(`/v1/integration/users/${church.maintenanceBotAuthId}`));
  });

  it("sends a person's confession and communion dates, but not those Khen Etfi recorded", () => {
    const bodies = core.acceptedBodiesPutTo(`${personPath(church.memberId)}/sacraments`) as {
      sacraments: KhenEtfiSacramentDate[];
    }[];

    assert.deepEqual(bodies, [{ sacraments: church.memberSacramentDatesRecordedInChurchAdmin }]);
    assert.ok(!bodies[0].sacraments.some(({ kind, date }) =>
      kind === church.memberSacramentDateRecordedByKhenEtfi.kind &&
      date === church.memberSacramentDateRecordedByKhenEtfi.date));
  });

  it("holds as many records per kind as Church Admin has, as it sent, and as the Core counts", () => {
    for (const kind of KHEN_ETFI_SYNC_KINDS) {
      const { source, syncState, core: coreCount } = firstReport.counts[kind];

      assert.equal(syncState, refsPutInFirstRunTo(KHEN_ETFI_CORE_COLLECTION_OF_KIND[kind]).size, kind);
      assert.equal(source, syncState, kind);
      assert.equal(syncState, coreCount, kind);
    }
    assert.equal(firstReport.outcomes.person.applied, firstReport.counts.person.syncState);
    assert.equal(firstReport.outcomes.person.failed, 0);
  });

  it("counts a user it could not send among Church Admin's users, so the totals tell", async ({ onTestFinished }) => {
    vi.spyOn(console, "error").mockImplementation(() => undefined);
    const userWithoutARef = await seedUserAccount({ approved: true, authId: `not a ref ${randomUUID()}` });
    const personId = await seedPersonInFamily();
    await linkPersonToUser(personId, userWithoutARef.uid);
    onTestFinished(() => linkPersonToUser(personId, null));

    const { counts: { user } } = await runKhenEtfiFirstSync({ eventTime: RERUN_AT, core: client });

    assert.equal(user.source, user.syncState + 1);
    assert.equal(user.syncState, user.core);
  });

  it("changes nothing in the Core when run again", async () => {
    const rerunFrom = core.received.length;

    const rerunReport = await runKhenEtfiFirstSync({ eventTime: RERUN_AT, core: client });

    const rerunPuts = putsSince(rerunFrom);
    assert.ok(rerunPuts.length >= firstRunPutPaths().length);
    for (const { path, answer } of rerunPuts) {
      const { applied, added } = answer.body as { applied?: boolean; added?: number };
      assert.ok(applied === false || added === 0, `${path} changed the Core`);
    }
    assert.deepEqual(
      rerunPuts.filter(({ path }) => path === personPath(church.memberId))
        .map(({ body }) => (body as { updated_at: string }).updated_at),
      [FIRST_RUN_UPDATED_AT],
    );
    assert.equal(rerunReport.outcomes.person.applied, 0);
    assert.equal(rerunReport.outcomes.sacraments.applied, 0);
  });

  it("goes on with the other records when one fails, and logs its ref but not its phone", async ({ onTestFinished }) => {
    const failingPersonId = await seedPersonInFamily({ studyYear: 4 });
    await seedOwnContact(failingPersonId, FAILING_PERSON_PHONE, true);
    const loggedErrors = vi.spyOn(console, "error").mockImplementation(() => undefined);
    core.answerPathWith(personPath(failingPersonId), { status: 503 });
    onTestFinished(() => core.answerPathWith(personPath(failingPersonId), null));
    const runFrom = core.received.length;

    const report = await runKhenEtfiFirstSync({ eventTime: RERUN_AT, core: client });

    assert.equal(report.outcomes.person.failed, 1);
    assert.equal(report.outcomes.person.not_applied, report.counts.person.syncState - 1);
    assert.ok(putsSince(runFrom).some(({ path }) => path === personPath(church.memberId)));
    assert.ok(putsSince(runFrom).some(({ path }) => path === `${personPath(church.memberId)}/sacraments`));
    const logText = JSON.stringify(loggedErrors.mock.calls);
    assert.match(logText, new RegExp(failingPersonId));
    assert.ok(!logText.includes(FAILING_PERSON_PHONE.slice("+20".length)));
  });

  it("sends an assignment as deleted once its servant is unapproved, and still counts it as Church Admin's", async () => {
    const servant = await seedUserAccount({ approved: true });
    await linkPersonToUser(await seedPersonInFamily(), servant.uid);
    const permissionId = await seedServantAssignment(servant.uid, { serviceId: church.serviceId });
    await runKhenEtfiFirstSync({ eventTime: RERUN_AT, core: client });
    await revokePermission(servant.uid, "approved");

    const { counts: { assignment } } = await runKhenEtfiFirstSync({ eventTime: SERVANT_UNAPPROVED_AT, core: client });

    const [deletedAssignment] = core.acceptedBodiesPutTo(`/v1/integration/assignments/s:${permissionId}`).slice(-1);
    assert.equal((deletedAssignment as { deleted?: boolean }).deleted, true);
    assert.equal(assignment.source, assignment.syncState);
  });

  it("counts a priest whose writeAllData grant was deleted as a viewer of every service and group, as it sends him", async () => {
    const formerPriest = await seedUserAccount({ approved: true });
    await linkPersonToUser(await seedPersonInFamily(), formerPriest.uid);
    for (const grant of ["readAllData", "writeAllData", "manageAllUsers"]) {
      await grantPermission(formerPriest.uid, grant);
    }
    await revokePermission(formerPriest.uid, "writeAllData");

    const { counts: { assignment } } = await runKhenEtfiFirstSync({ eventTime: WRITE_GRANT_DELETED_AT, core: client });

    assert.equal(assignment.source, assignment.syncState);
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
    assert.equal(plan.steps.length, STEP_OF_PATH.length);
    assert.ok(plan.steps.every((step) => step.records >= 1));
  });
});
