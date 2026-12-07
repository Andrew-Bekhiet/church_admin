import assert from "node:assert/strict";
import { after, before, beforeEach, describe, it, mock } from "node:test";
import {
  ensureStudyYearsAndPersonTypesExist,
  runSql,
  seedGroup,
  seedServiceForYears,
  tableRowOf,
} from "../support/local_hasura";
import {
  grantPermission,
  linkPersonToUser,
  revokePermission,
  reassignServantAssignment,
  rowWhere,
  seedArea,
  seedPersonInFamily,
  seedServantAssignment,
  seedUserAccount,
} from "../support/khen_etfi_seeds";
import {
  HasuraEventFixture,
  KhenEtfiTestEnvironment,
  hasuraEventOf,
  hasuraEventsRecordedFor,
  latestHasuraEventRecordedFor,
  postToSyncToKhenEtfi,
  startKhenEtfiTestEnvironment,
} from "../support/khen_etfi_webhook";

const ASSIGNED_AT = "2026-11-21T09:00:00.123456";
const CHANGED_AT = "2026-11-22T10:30:00.654321";
const ASSIGNED_UPDATED_AT = "2026-11-21T09:00:00.123Z";
const CHANGED_UPDATED_AT = "2026-11-22T10:30:00.654Z";

function assignmentPath(permissionId: string): string {
  return `/v1/integration/assignments/s:${permissionId}`;
}

function adminOnRowOf(permissionId: string): Promise<Record<string, unknown>> {
  return rowWhere("auth.users_admin_on", `permission_id = '${permissionId}'`);
}

describe("syncToKhenEtfi for servant assignments", () => {
  let environment: KhenEtfiTestEnvironment;

  before(async () => {
    environment = await startKhenEtfiTestEnvironment();
    await ensureStudyYearsAndPersonTypesExist();
  });

  after(() => environment.restore());

  beforeEach(() => {
    environment.core.received.length = 0;
    mock.restoreAll();
  });

  function post(fixture: HasuraEventFixture): Promise<number> {
    return postToSyncToKhenEtfi(hasuraEventOf(fixture));
  }

  async function seedServant() {
    const { uid } = await seedUserAccount({ approved: true });
    const personId = await seedPersonInFamily();
    await linkPersonToUser(personId, uid);

    return { uid, personId };
  }

  async function postInsertOf(permissionId: string): Promise<number> {
    return postToSyncToKhenEtfi(await latestHasuraEventRecordedFor({
      qualifiedTable: "auth.users_admin_on",
      op: "INSERT",
      rowId: permissionId,
      rowIdColumn: "permission_id",
      createdAt: ASSIGNED_AT,
    }));
  }

  it("sends a service servant limited to his gender and year who may edit and manage servants", async () => {
    const { uid, personId } = await seedServant();
    const serviceId = await seedServiceForYears(4, 6);
    const permissionId = await seedServantAssignment(
      uid,
      { serviceId, serviceGender: true, serviceStudyYear: 5 },
      { allowEdit: true, adminOnUsers: true },
    );

    assert.equal(await postInsertOf(permissionId), 200);

    assert.deepEqual(environment.core.acceptedBodiesPutTo(assignmentPath(permissionId)), [{
      kind: "servant",
      person_ref: personId,
      cohort_ref: `svc:${serviceId}`,
      scope: { gender: "male", study_year: 5 },
      permissions: ["view", "set_rule", "follow_servants"],
      updated_at: ASSIGNED_UPDATED_AT,
    }]);
  });

  it("sends a group servant who may only view, for every gender and year", async () => {
    const { uid, personId } = await seedServant();
    const groupId = await seedGroup(await seedServiceForYears(4, 6));
    const permissionId = await seedServantAssignment(uid, { groupId });

    await postInsertOf(permissionId);

    assert.deepEqual(environment.core.acceptedBodiesPutTo(assignmentPath(permissionId)), [{
      kind: "servant",
      person_ref: personId,
      cohort_ref: `grp:${groupId}`,
      scope: { gender: null, study_year: null },
      permissions: ["view"],
      updated_at: ASSIGNED_UPDATED_AT,
    }]);
  });

  it("never sends an area servant", async () => {
    const { uid } = await seedServant();
    const permissionId = await seedServantAssignment(uid, { areaId: await seedArea() });

    const status = await postInsertOf(permissionId);

    assert.equal(status, 200);
    assert.deepEqual(environment.core.received, []);
  });

  it("sends nothing for a servant limited to KG 1 and warns with the permission id", async () => {
    const warned = mock.method(console, "warn", () => undefined);
    const { uid } = await seedServant();
    const permissionId = await seedServantAssignment(uid, {
      serviceId: await seedServiceForYears(-1, 4),
      serviceStudyYear: -1,
    });

    const status = await postInsertOf(permissionId);

    assert.equal(status, 200);
    assert.deepEqual(environment.core.received, []);
    assert.match(JSON.stringify(warned.mock.calls.map((call) => call.arguments)), new RegExp(permissionId));
  });

  it("resends an assignment whose permissions and scope change, with a newer updated_at", async () => {
    const { uid, personId } = await seedServant();
    const serviceId = await seedServiceForYears(4, 6);
    const permissionId = await seedServantAssignment(uid, { serviceId });
    await postInsertOf(permissionId);
    const rowBefore = await adminOnRowOf(permissionId);

    await reassignServantAssignment(
      permissionId,
      { serviceId, serviceGender: false, serviceStudyYear: 6 },
      { allowEdit: true },
    );
    await post({
      qualifiedTable: "auth.users_admin_on",
      op: "UPDATE",
      oldRow: rowBefore,
      newRow: await adminOnRowOf(permissionId),
      createdAt: CHANGED_AT,
    });

    assert.deepEqual(environment.core.acceptedBodiesPutTo(assignmentPath(permissionId))[1], {
      kind: "servant",
      person_ref: personId,
      cohort_ref: `svc:${serviceId}`,
      scope: { gender: "female", study_year: 6 },
      permissions: ["view", "set_rule"],
      updated_at: CHANGED_UPDATED_AT,
    });
  });

  it("deletes an assignment that moves from a service to an area", async () => {
    const { uid, personId } = await seedServant();
    const serviceId = await seedServiceForYears(4, 6);
    const permissionId = await seedServantAssignment(uid, { serviceId });
    await postInsertOf(permissionId);
    const rowBefore = await adminOnRowOf(permissionId);

    await reassignServantAssignment(permissionId, { areaId: await seedArea() });
    await post({
      qualifiedTable: "auth.users_admin_on",
      op: "UPDATE",
      oldRow: rowBefore,
      newRow: await adminOnRowOf(permissionId),
      createdAt: CHANGED_AT,
    });

    assert.deepEqual(environment.core.acceptedBodiesPutTo(assignmentPath(permissionId))[1], {
      kind: "servant",
      person_ref: personId,
      cohort_ref: `svc:${serviceId}`,
      scope: { gender: null, study_year: null },
      permissions: ["view"],
      deleted: true,
      updated_at: CHANGED_UPDATED_AT,
    });
  });

  it("deletes a removed assignment with a newer updated_at", async () => {
    const { uid } = await seedServant();
    const permissionId = await seedServantAssignment(uid, {
      serviceId: await seedServiceForYears(4, 6),
    });
    await postInsertOf(permissionId);
    const row = await adminOnRowOf(permissionId);

    await runSql(`delete from auth.users_admin_on where permission_id = '${permissionId}';`);
    await post({
      qualifiedTable: "auth.users_admin_on",
      op: "DELETE",
      oldRow: row,
      createdAt: CHANGED_AT,
    });

    const [sent, deleted] = environment.core.acceptedBodiesPutTo(assignmentPath(permissionId));
    assert.deepEqual(deleted, { ...(sent as object), deleted: true, updated_at: CHANGED_UPDATED_AT });
  });

  it("sends a servant's assignments once his person is linked, and deletes them when unlinked", async () => {
    const { uid } = await seedUserAccount({ approved: true });
    const personId = await seedPersonInFamily();
    const permissionId = await seedServantAssignment(uid, {
      serviceId: await seedServiceForYears(4, 6),
    });
    await postInsertOf(permissionId);
    const unlinkedPersonRow = await tableRowOf("public.persons", personId);

    await linkPersonToUser(personId, uid);
    const linkedPersonRow = await tableRowOf("public.persons", personId);
    await post({
      qualifiedTable: "public.persons",
      op: "UPDATE",
      oldRow: unlinkedPersonRow,
      newRow: linkedPersonRow,
      createdAt: ASSIGNED_AT,
    });
    await linkPersonToUser(personId, null);
    await post({
      qualifiedTable: "public.persons",
      op: "UPDATE",
      oldRow: linkedPersonRow,
      newRow: await tableRowOf("public.persons", personId),
      createdAt: CHANGED_AT,
    });

    const bodies = environment.core.acceptedBodiesPutTo(assignmentPath(permissionId)) as {
      person_ref: string;
      deleted?: boolean;
      updated_at: string;
    }[];
    assert.deepEqual(
      bodies.map(({ person_ref, deleted, updated_at }) => ({ person_ref, deleted, updated_at })),
      [
        { person_ref: personId, deleted: undefined, updated_at: ASSIGNED_UPDATED_AT },
        { person_ref: personId, deleted: true, updated_at: CHANGED_UPDATED_AT },
      ],
    );
  });

  it("sends a servant's assignment once he is approved, and deletes it when the approval is taken away", async () => {
    const { uid } = await seedUserAccount({ approved: false });
    await linkPersonToUser(await seedPersonInFamily(), uid);
    const permissionId = await seedServantAssignment(uid, {
      serviceId: await seedServiceForYears(4, 6),
    });
    await postInsertOf(permissionId);

    await grantPermission(uid, "approved");
    await post({
      qualifiedTable: "auth.users_permissions",
      op: "INSERT",
      newRow: { uid, permission: "approved" },
      createdAt: ASSIGNED_AT,
    });
    await revokePermission(uid, "approved");
    await post({
      qualifiedTable: "auth.users_permissions",
      op: "DELETE",
      oldRow: { uid, permission: "approved" },
      createdAt: CHANGED_AT,
    });

    const bodies = environment.core.acceptedBodiesPutTo(assignmentPath(permissionId)) as {
      deleted?: boolean;
      updated_at: string;
    }[];
    assert.deepEqual(
      bodies.map(({ deleted, updated_at }) => ({ deleted, updated_at })),
      [
        { deleted: undefined, updated_at: ASSIGNED_UPDATED_AT },
        { deleted: true, updated_at: CHANGED_UPDATED_AT },
      ],
    );
  });

  it("deletes every assignment of a servant whose account becomes an automated one", async () => {
    const { uid } = await seedServant();
    const permissionId = await seedServantAssignment(uid, {
      serviceId: await seedServiceForYears(4, 6),
    });
    for (const grant of ["readAllData", "writeAllData", "manageAllUsers"]) {
      await grantPermission(uid, grant);
    }
    await post({
      qualifiedTable: "auth.users_permissions",
      op: "INSERT",
      newRow: { uid, permission: "manageAllUsers" },
      createdAt: ASSIGNED_AT,
    });
    const botType = `bot_${uid.replace(/-/g, "_")}`;

    await runSql(
      `insert into auth.user_types (name) values ('${botType}');
       update auth.users_data
       set user_type = '${botType}', auth_id = 'non-human:${botType}'
       where uid = '${uid}';`,
    );
    await postToSyncToKhenEtfi(await latestHasuraEventRecordedFor({
      qualifiedTable: "auth.users_data",
      op: "UPDATE",
      rowId: uid,
      rowIdColumn: "uid",
      createdAt: CHANGED_AT,
    }));

    const historyOf = (path: string) => (
      environment.core.acceptedBodiesPutTo(path) as { deleted?: boolean; updated_at: string }[]
    ).map(({ deleted, updated_at }) => ({ deleted, updated_at }));
    assert.deepEqual(
      {
        servant: historyOf(assignmentPath(permissionId)),
        priest: historyOf(`/v1/integration/assignments/p:${uid}`),
      },
      {
        servant: [
          { deleted: undefined, updated_at: ASSIGNED_UPDATED_AT },
          { deleted: true, updated_at: CHANGED_UPDATED_AT },
        ],
        priest: [
          { deleted: undefined, updated_at: ASSIGNED_UPDATED_AT },
          { deleted: true, updated_at: CHANGED_UPDATED_AT },
        ],
      },
    );
  });

  it("records no event for the Core when only a servant's export or attendance rights change", async () => {
    const { uid } = await seedServant();
    const permissionId = await seedServantAssignment(uid, {
      serviceId: await seedServiceForYears(4, 6),
    });

    await runSql(
      `update auth.users_admin_on
       set service_allow_export = true, service_allow_record_attendance = true
       where permission_id = '${permissionId}';`,
    );

    assert.deepEqual(
      await hasuraEventsRecordedFor({
        qualifiedTable: "auth.users_admin_on",
        op: "UPDATE",
        rowId: permissionId,
        rowIdColumn: "permission_id",
      }),
      [],
    );
  });
});
