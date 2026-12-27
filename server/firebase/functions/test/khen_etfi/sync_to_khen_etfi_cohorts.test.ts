import assert from "node:assert/strict";
import { afterAll, beforeAll, beforeEach, describe, it } from "vitest";
import {
  ensureStudyYearsAndPersonTypesExist,
  hardDeleteRow,
  seedClass,
  seedGroup,
  seedServiceForYears,
  softDeleteRow,
} from "../support/local_hasura";
import {
  KhenEtfiTestEnvironment,
  latestHasuraEventRecordedFor,
  postToSyncToKhenEtfi,
  startKhenEtfiTestEnvironment,
} from "../support/khen_etfi_webhook";

const INSERTED_AT = "2026-11-21T09:00:00.123456";
const DELETED_AT = "2026-11-22T10:30:00.654321";

function cohortPath(ref: string): string {
  return `/v1/integration/cohorts/${ref}`;
}

describe("syncToKhenEtfi for services, groups and classes", () => {
  let environment: KhenEtfiTestEnvironment;

  beforeAll(async () => {
    environment = await startKhenEtfiTestEnvironment();
    await ensureStudyYearsAndPersonTypesExist();
  });

  afterAll(() => environment.restore());

  beforeEach(() => {
    environment.core.received.length = 0;
  });

  function cohortRequestsReceived() {
    return environment.core.received.filter((request) => request.path.startsWith(cohortPath("")));
  }

  async function postInsertThenSoftDeletion(
    qualifiedTable: string,
    id: string,
  ): Promise<unknown[]> {
    await postToSyncToKhenEtfi(await latestHasuraEventRecordedFor({
      qualifiedTable,
      op: "INSERT",
      rowId: id,
      createdAt: INSERTED_AT,
    }));
    await softDeleteRow(qualifiedTable, id);
    await postToSyncToKhenEtfi(await latestHasuraEventRecordedFor({
      qualifiedTable,
      op: "UPDATE",
      rowId: id,
      createdAt: DELETED_AT,
    }));

    return cohortRequestsReceived().map((request) => request.body);
  }

  async function postInsertThenHardDeletion(
    qualifiedTable: string,
    id: string,
  ): Promise<unknown[]> {
    await postToSyncToKhenEtfi(await latestHasuraEventRecordedFor({
      qualifiedTable,
      op: "INSERT",
      rowId: id,
      createdAt: INSERTED_AT,
    }));
    await hardDeleteRow(qualifiedTable, id);
    await postToSyncToKhenEtfi(await latestHasuraEventRecordedFor({
      qualifiedTable,
      op: "DELETE",
      rowId: id,
      createdAt: DELETED_AT,
    }));

    return cohortRequestsReceived().map((request) => request.body);
  }

  it("sends a single-year service with its year, then its soft deletion", async () => {
    const serviceId = await seedServiceForYears(4, 4);

    const bodies = await postInsertThenSoftDeletion("public.services", serviceId);

    assert.deepEqual(cohortRequestsReceived().map((request) => request.path), [
      cohortPath(`svc:${serviceId}`),
      cohortPath(`svc:${serviceId}`),
    ]);
    assert.deepEqual(bodies, [
      {
        name: `service ${serviceId}`,
        kind: "service",
        parent_ref: null,
        study_year: 4,
        updated_at: "2026-11-21T09:00:00.123Z",
      },
      {
        name: `service ${serviceId}`,
        kind: "service",
        parent_ref: null,
        study_year: 4,
        deleted: true,
        updated_at: "2026-11-22T10:30:00.654Z",
      },
    ]);
  });

  it("sends a service covering several years without a year, then its hard deletion", async () => {
    const serviceId = await seedServiceForYears(4, 6);

    const bodies = await postInsertThenHardDeletion("public.services", serviceId);

    assert.deepEqual(bodies, [
      {
        name: `service ${serviceId}`,
        kind: "service",
        parent_ref: null,
        study_year: null,
        updated_at: "2026-11-21T09:00:00.123Z",
      },
      {
        name: `service ${serviceId}`,
        kind: "service",
        parent_ref: null,
        study_year: null,
        deleted: true,
        updated_at: "2026-11-22T10:30:00.654Z",
      },
    ]);
  });

  it("sends a group without a parent or a year, then its soft deletion", async () => {
    const groupId = await seedGroup(await seedServiceForYears(4, 4));

    const bodies = await postInsertThenSoftDeletion("public.groups", groupId);

    assert.deepEqual(cohortRequestsReceived().map((request) => request.path), [
      cohortPath(`grp:${groupId}`),
      cohortPath(`grp:${groupId}`),
    ]);
    assert.deepEqual(bodies, [
      {
        name: `group ${groupId}`,
        kind: "group",
        parent_ref: null,
        study_year: null,
        updated_at: "2026-11-21T09:00:00.123Z",
      },
      {
        name: `group ${groupId}`,
        kind: "group",
        parent_ref: null,
        study_year: null,
        deleted: true,
        updated_at: "2026-11-22T10:30:00.654Z",
      },
    ]);
  });

  it("sends a single-year class under its service, then its hard deletion", async () => {
    const serviceId = await seedServiceForYears(4, 6);
    const classId = await seedClass(serviceId, 5, 5);

    const bodies = await postInsertThenHardDeletion("public.classes", classId);

    assert.deepEqual(cohortRequestsReceived().map((request) => request.path), [
      cohortPath(`cls:${classId}`),
      cohortPath(`cls:${classId}`),
    ]);
    assert.deepEqual(bodies, [
      {
        name: `class ${classId}`,
        kind: "class",
        parent_ref: `svc:${serviceId}`,
        study_year: 5,
        updated_at: "2026-11-21T09:00:00.123Z",
      },
      {
        name: `class ${classId}`,
        kind: "class",
        parent_ref: `svc:${serviceId}`,
        study_year: 5,
        deleted: true,
        updated_at: "2026-11-22T10:30:00.654Z",
      },
    ]);
  });

  it("sends a class covering several years without a year, then its soft deletion", async () => {
    const serviceId = await seedServiceForYears(4, 6);
    const classId = await seedClass(serviceId, 4, 6);

    const bodies = await postInsertThenSoftDeletion("public.classes", classId);

    assert.deepEqual(
      bodies.map((body) => (body as { study_year: unknown }).study_year),
      [null, null],
    );
    assert.equal((bodies[1] as { deleted?: boolean }).deleted, true);
  });
});
