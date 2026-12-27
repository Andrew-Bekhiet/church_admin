import assert from "node:assert/strict";
import { afterAll, beforeAll, beforeEach, describe, it, vi } from "vitest";
import {
  ensureStudyYearsAndPersonTypesExist,
  hardDeleteRow,
  seedGroup,
  seedServiceForYears,
  softDeleteRow,
  tableRowOf,
} from "../support/local_hasura";
import {
  grantPermission,
  linkPersonToUser,
  revokePermission,
  seedPersonInFamily,
  seedUserAccount,
} from "../support/khen_etfi_seeds";
import {
  HasuraEventFixture,
  KhenEtfiTestEnvironment,
  hasuraEventOf,
  postToSyncToKhenEtfi,
  startKhenEtfiTestEnvironment,
} from "../support/khen_etfi_webhook";

const GRANTED_AT = "2026-11-21T09:00:00.123456";
const CHANGED_AT = "2026-11-22T10:30:00.654321";
const GRANTED_UPDATED_AT = "2026-11-21T09:00:00.123Z";
const CHANGED_UPDATED_AT = "2026-11-22T10:30:00.654Z";
const ALL_CHURCH_WIDE_GRANTS = ["readAllData", "writeAllData", "manageAllUsers"];

function priestPath(uid: string): string {
  return `/v1/integration/assignments/p:${uid}`;
}

function churchWidePath(uid: string, cohortRef: string): string {
  return `/v1/integration/assignments/cw:${uid}:${cohortRef}`;
}

describe("syncToKhenEtfi for church-wide grants", () => {
  let environment: KhenEtfiTestEnvironment;

  beforeAll(async () => {
    environment = await startKhenEtfiTestEnvironment();
    await ensureStudyYearsAndPersonTypesExist();
  });

  afterAll(() => environment.restore());

  beforeEach(() => {
    environment.core.received.length = 0;
    vi.restoreAllMocks();
  });

  function post(fixture: HasuraEventFixture): Promise<number> {
    return postToSyncToKhenEtfi(hasuraEventOf(fixture));
  }

  async function seedApprovedUserHolding(grants: string[]) {
    const { uid } = await seedUserAccount({ approved: true });
    const personId = await seedPersonInFamily();
    await linkPersonToUser(personId, uid);

    for (const grant of grants) await grantPermission(uid, grant);

    return { uid, personId };
  }

  function postGranted(uid: string, permission: string, createdAt = GRANTED_AT) {
    return post({
      qualifiedTable: "auth.users_permissions",
      op: "INSERT",
      newRow: { uid, permission },
      createdAt,
    });
  }

  it("makes a user the priest once he holds all three church-wide grants", async () => {
    const { uid, personId } = await seedApprovedUserHolding(ALL_CHURCH_WIDE_GRANTS);

    const status = await postGranted(uid, "manageAllUsers");

    assert.equal(status, 200);
    assert.deepEqual(environment.core.acceptedBodiesPutTo(priestPath(uid)), [
      { kind: "priest", person_ref: personId, updated_at: GRANTED_UPDATED_AT },
    ]);
  });

  it("replaces the priest with view and set_rule on every service and group when manageAllUsers is taken away", async () => {
    const { uid, personId } = await seedApprovedUserHolding(ALL_CHURCH_WIDE_GRANTS);
    const serviceId = await seedServiceForYears(4, 6);
    const groupId = await seedGroup(serviceId);
    await postGranted(uid, "manageAllUsers");

    await revokePermission(uid, "manageAllUsers");
    await post({
      qualifiedTable: "auth.users_permissions",
      op: "DELETE",
      oldRow: { uid, permission: "manageAllUsers" },
      createdAt: CHANGED_AT,
    });

    assert.deepEqual(environment.core.acceptedBodiesPutTo(priestPath(uid)), [
      { kind: "priest", person_ref: personId, updated_at: GRANTED_UPDATED_AT },
      { kind: "priest", person_ref: personId, deleted: true, updated_at: CHANGED_UPDATED_AT },
    ]);
    assert.deepEqual(
      [`svc:${serviceId}`, `grp:${groupId}`].flatMap((cohortRef) =>
        environment.core.acceptedBodiesPutTo(churchWidePath(uid, cohortRef))),
      [`svc:${serviceId}`, `grp:${groupId}`].map((cohortRef) => ({
        kind: "servant",
        person_ref: personId,
        cohort_ref: cohortRef,
        scope: { gender: null, study_year: null },
        permissions: ["view", "set_rule"],
        updated_at: CHANGED_UPDATED_AT,
      })),
    );
  });

  it("lets every holder of readAllData view a new service, and deletes it when the service is soft-deleted", async () => {
    const { uid, personId } = await seedApprovedUserHolding(["readAllData"]);
    const serviceId = await seedServiceForYears(4, 6);
    await post({
      qualifiedTable: "public.services",
      op: "INSERT",
      newRow: await tableRowOf("public.services", serviceId),
      createdAt: GRANTED_AT,
    });
    const rowBefore = await tableRowOf("public.services", serviceId);

    await softDeleteRow("public.services", serviceId);
    await post({
      qualifiedTable: "public.services",
      op: "UPDATE",
      oldRow: rowBefore,
      newRow: await tableRowOf("public.services", serviceId),
      createdAt: CHANGED_AT,
    });

    const viewOfService = {
      kind: "servant",
      person_ref: personId,
      cohort_ref: `svc:${serviceId}`,
      scope: { gender: null, study_year: null },
      permissions: ["view"],
    };
    assert.deepEqual(environment.core.acceptedBodiesPutTo(churchWidePath(uid, `svc:${serviceId}`)), [
      { ...viewOfService, updated_at: GRANTED_UPDATED_AT },
      { ...viewOfService, deleted: true, updated_at: CHANGED_UPDATED_AT },
    ]);
  });

  it("deletes a holder's view of a hard-deleted group", async () => {
    const { uid } = await seedApprovedUserHolding(["readAllData"]);
    const groupId = await seedGroup(await seedServiceForYears(4, 6));
    await post({
      qualifiedTable: "public.groups",
      op: "INSERT",
      newRow: await tableRowOf("public.groups", groupId),
      createdAt: GRANTED_AT,
    });
    const row = await tableRowOf("public.groups", groupId);

    await hardDeleteRow("public.groups", groupId);
    await post({ qualifiedTable: "public.groups", op: "DELETE", oldRow: row, createdAt: CHANGED_AT });

    const bodies = environment.core.acceptedBodiesPutTo(churchWidePath(uid, `grp:${groupId}`)) as {
      deleted?: boolean;
      updated_at: string;
    }[];
    assert.deepEqual(
      bodies.map(({ deleted, updated_at }) => ({ deleted, updated_at })),
      [
        { deleted: undefined, updated_at: GRANTED_UPDATED_AT },
        { deleted: true, updated_at: CHANGED_UPDATED_AT },
      ],
    );
  });

  it("deletes the priest when his person is unlinked from his account", async () => {
    const { uid, personId } = await seedApprovedUserHolding(ALL_CHURCH_WIDE_GRANTS);
    await postGranted(uid, "manageAllUsers");
    const linkedRow = await tableRowOf("public.persons", personId);

    await linkPersonToUser(personId, null);
    await post({
      qualifiedTable: "public.persons",
      op: "UPDATE",
      oldRow: linkedRow,
      newRow: await tableRowOf("public.persons", personId),
      createdAt: CHANGED_AT,
    });

    assert.deepEqual(environment.core.acceptedBodiesPutTo(priestPath(uid)), [
      { kind: "priest", person_ref: personId, updated_at: GRANTED_UPDATED_AT },
      { kind: "priest", person_ref: personId, deleted: true, updated_at: CHANGED_UPDATED_AT },
    ]);
  });

  it("resends a lost priest deletion with the same updated_at when Hasura retries", async () => {
    vi.spyOn(console, "error").mockImplementation(() => undefined);
    const { uid, personId } = await seedApprovedUserHolding(ALL_CHURCH_WIDE_GRANTS);
    await postGranted(uid, "manageAllUsers");
    await revokePermission(uid, "readAllData");
    const revocation = hasuraEventOf({
      qualifiedTable: "auth.users_permissions",
      op: "DELETE",
      oldRow: { uid, permission: "readAllData" },
      createdAt: CHANGED_AT,
    });

    environment.core.answerPathWith(priestPath(uid), { status: 503 });
    const failedStatus = await postToSyncToKhenEtfi(revocation);
    environment.core.answerPathWith(priestPath(uid), null);
    const retriedStatus = await postToSyncToKhenEtfi(revocation);

    assert.deepEqual([failedStatus, retriedStatus], [503, 200]);
    assert.deepEqual(environment.core.acceptedBodiesPutTo(priestPath(uid)), [
      { kind: "priest", person_ref: personId, updated_at: GRANTED_UPDATED_AT },
      { kind: "priest", person_ref: personId, deleted: true, updated_at: CHANGED_UPDATED_AT },
    ]);
  });
});
