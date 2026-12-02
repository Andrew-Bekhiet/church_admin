import assert from "node:assert/strict";
import { after, before, beforeEach, describe, it } from "node:test";
import {
  ensureStudyYearsAndPersonTypesExist,
  hardDeleteRow,
  seedClass,
  seedGroup,
  seedServiceForYears,
  softDeleteRow,
  tableRowOf,
} from "../support/local_hasura";
import {
  KhenEtfiTestEnvironment,
  hasuraEventOf,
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

  before(async () => {
    environment = await startKhenEtfiTestEnvironment();
    await ensureStudyYearsAndPersonTypesExist();
  });

  after(() => environment.restore());

  beforeEach(() => {
    environment.core.received.length = 0;
  });

  async function postInsertThenDeletion(
    qualifiedTable: string,
    id: string,
    deleteRow: (qualifiedTable: string, id: string) => Promise<void>,
  ): Promise<unknown[]> {
    const insertedRow = await tableRowOf(qualifiedTable, id);
    await postToSyncToKhenEtfi(hasuraEventOf({
      qualifiedTable,
      op: "INSERT",
      newRow: insertedRow,
      createdAt: INSERTED_AT,
    }));
    await deleteRow(qualifiedTable, id);
    const deletionEvent = deleteRow === hardDeleteRow
      ? { op: "DELETE" as const, oldRow: insertedRow }
      : {
        op: "UPDATE" as const,
        oldRow: insertedRow,
        newRow: await tableRowOf(qualifiedTable, id),
      };
    await postToSyncToKhenEtfi(hasuraEventOf({
      qualifiedTable,
      ...deletionEvent,
      createdAt: DELETED_AT,
    }));

    return environment.core.received.map((request) => request.body);
  }

  it("sends a single-year service with its year, then its soft deletion", async () => {
    const serviceId = await seedServiceForYears(4, 4);

    const bodies = await postInsertThenDeletion("public.services", serviceId, softDeleteRow);

    assert.deepEqual(environment.core.received.map((request) => request.path), [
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

  it("resends the same updated_at when Hasura retries the event", async () => {
    const serviceId = await seedServiceForYears(4, 4);
    const insertEvent = hasuraEventOf({
      qualifiedTable: "public.services",
      op: "INSERT",
      newRow: await tableRowOf("public.services", serviceId),
      createdAt: INSERTED_AT,
    });

    await postToSyncToKhenEtfi(insertEvent);
    await postToSyncToKhenEtfi(insertEvent);

    const [firstBody, retriedBody] = environment.core.bodiesPutTo(
      cohortPath(`svc:${serviceId}`),
    );
    assert.deepEqual(retriedBody, firstBody);
  });

  it("sends a service covering several years without a year, then its hard deletion", async () => {
    const serviceId = await seedServiceForYears(4, 6);

    const bodies = await postInsertThenDeletion("public.services", serviceId, hardDeleteRow);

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

    const bodies = await postInsertThenDeletion("public.groups", groupId, softDeleteRow);

    assert.deepEqual(environment.core.received.map((request) => request.path), [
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

    const bodies = await postInsertThenDeletion("public.classes", classId, hardDeleteRow);

    assert.deepEqual(environment.core.received.map((request) => request.path), [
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

    const bodies = await postInsertThenDeletion("public.classes", classId, softDeleteRow);

    assert.deepEqual(
      bodies.map((body) => (body as { study_year: unknown }).study_year),
      [null, null],
    );
    assert.equal((bodies[1] as { deleted?: boolean }).deleted, true);
  });
});
