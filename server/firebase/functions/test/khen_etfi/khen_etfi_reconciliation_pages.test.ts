import assert from "node:assert/strict";
import { afterAll, beforeAll, beforeEach, describe, it } from "vitest";
import { reconcileRunDifferencesOf } from "../../src/khen_etfi/application/reconcile_khen_etfi_kind";
import { KhenEtfiCoreClient } from "../../src/khen_etfi/core/khen_etfi_core_client";
import { KHEN_ETFI_SYNC_KINDS } from "../../src/khen_etfi/domain/khen_etfi_record";
import { FakeKhenEtfiCore, startFakeKhenEtfiCore } from "../support/fake_khen_etfi_core";
import {
  ADDED_AT,
  post,
  seedServiceAndClassMembershipsAlreadySent,
} from "../support/khen_etfi_membership_events";
import {
  clearKhenEtfiSyncState,
  linkPersonToUser,
  rowWhere,
  seedPersonInFamily,
  seedServantAssignment,
  seedUserAccount,
} from "../support/khen_etfi_seeds";
import { KhenEtfiTestEnvironment, startKhenEtfiTestEnvironment } from "../support/khen_etfi_webhook";
import {
  ensureStudyYearsAndPersonTypesExist,
  runSql,
  seedClass,
  seedServiceForYears,
  tableRowOf,
} from "../support/local_hasura";

const PATH_PREFIX_OF_KIND = {
  person: "/v1/integration/people/",
  cohort: "/v1/integration/cohorts/",
  user: "/v1/integration/users/",
  assignment: "/v1/integration/assignments/",
} as const;

describe("the updated_at a reconciliation reports", () => {
  let environment: KhenEtfiTestEnvironment;
  let client: KhenEtfiCoreClient;

  beforeAll(async () => {
    await ensureStudyYearsAndPersonTypesExist();
    await clearKhenEtfiSyncState();
    environment = await startKhenEtfiTestEnvironment();
    client = new KhenEtfiCoreClient({ baseUrl: environment.core.baseUrl, integrationKey: "the-integration-key" });
  });

  afterAll(() => environment.restore());

  it("equals what the triggers sent, so nothing they synced is reported stale", async () => {
    const serviceId = await seedServiceForYears(4, 6);
    const classId = await seedClass(serviceId, 4, 4);
    const personId = await seedPersonInFamily({ studyYear: 4 });
    const servant = await seedUserAccount({ approved: true });
    const servantPersonId = await seedPersonInFamily();
    await linkPersonToUser(servantPersonId, servant.uid);
    const permissionId = await seedServantAssignment(servant.uid, { serviceId });
    const insertEventOf = async (qualifiedTable: string, newRow: Record<string, unknown>) => {
      assert.equal(await post({ qualifiedTable, op: "INSERT", newRow, createdAt: ADDED_AT }), 200);
    };
    await insertEventOf("public.services", await tableRowOf("public.services", serviceId));
    await insertEventOf("public.classes", await tableRowOf("public.classes", classId));
    await insertEventOf("public.persons", await tableRowOf("public.persons", personId));
    await insertEventOf("public.persons", await tableRowOf("public.persons", servantPersonId));
    await seedServiceAndClassMembershipsAlreadySent(personId, serviceId);
    await insertEventOf("auth.users_data", await rowWhere("auth.users_data", `uid = '${servant.uid}'`));
    await insertEventOf(
      "auth.users_admin_on",
      await rowWhere("auth.users_admin_on", `permission_id = '${permissionId}'`),
    );
    const sentUpdatedAtByPath = new Map(
      environment.core.received
        .filter((request) => request.method === "PUT")
        .map((request) => [request.path, (request.body as { updated_at: string }).updated_at]),
    );

    for (const kind of KHEN_ETFI_SYNC_KINDS) {
      const differences = await reconcileRunDifferencesOf(kind, { core: client, afterResend: false });

      assert.deepEqual(differences, { missing: [], stale: [], extra: [] }, kind);
    }
    const reportedItems = environment.core.reconcilePages()
      .flatMap((page) => page.body.items.map((item) => ({ kind: page.body.kind, ...item })));
    assert.deepEqual(
      reportedItems.map(({ kind, ref, updated_at: updatedAt }) => ({
        path: `${PATH_PREFIX_OF_KIND[kind as keyof typeof PATH_PREFIX_OF_KIND]}${ref}`,
        updatedAt,
      })).sort((a, b) => a.path.localeCompare(b.path)),
      [...sentUpdatedAtByPath.entries()]
        .map(([path, updatedAt]) => ({ path, updatedAt }))
        .sort((a, b) => a.path.localeCompare(b.path)),
    );
    assert.ok(sentUpdatedAtByPath.has(`/v1/integration/assignments/m:cls:${classId}:${personId}`));
    assert.ok(sentUpdatedAtByPath.has(`/v1/integration/users/${servant.authId}`));
    assert.ok(sentUpdatedAtByPath.has(`/v1/integration/assignments/s:${permissionId}`));
    assert.ok([...sentUpdatedAtByPath.values()].every((updatedAt) => updatedAt === "2026-11-21T09:00:00.123Z"));
  });
});

describe("reconcileRunDifferencesOf pages", () => {
  let core: FakeKhenEtfiCore;
  let client: KhenEtfiCoreClient;

  beforeAll(async () => {
    core = await startFakeKhenEtfiCore();
    client = new KhenEtfiCoreClient({ baseUrl: core.baseUrl, integrationKey: "the-integration-key" });
  });

  afterAll(async () => {
    await clearKhenEtfiSyncState();
    await core.close();
  });

  beforeEach(async () => {
    core.received.length = 0;
    await clearKhenEtfiSyncState();
  });

  async function seedUserSyncStateRows(count: number): Promise<void> {
    await runSql(
      `insert into integration.khen_etfi_sync_state (kind, ref, payload, updated_at)
       select 'user', 'page-' || lpad(n::text, 5, '0'), '{}'::jsonb, '2026-11-21T09:00:00Z'
       from generate_series(1, ${count}) as n;`,
    );
  }

  function pageShapes() {
    return core.reconcilePages().map(({ body }) => ({
      items: body.items.length,
      lastPage: body.last_page,
      afterResend: body.after_resend === true,
    }));
  }

  it("still sends one last page for a kind with no records", async () => {
    await reconcileRunDifferencesOf("cohort", { core: client, afterResend: false });

    assert.deepEqual(pageShapes(), [{ items: 0, lastPage: true, afterResend: false }]);
  });

  it("sends exactly 1000 refs as one last page", async () => {
    await seedUserSyncStateRows(1000);

    await reconcileRunDifferencesOf("user", { core: client, afterResend: false });

    assert.deepEqual(pageShapes(), [{ items: 1000, lastPage: true, afterResend: false }]);
  });

  it("splits 1001 refs over two pages of one run, marking only the first after a resend", async () => {
    await seedUserSyncStateRows(1001);

    const differences = await reconcileRunDifferencesOf("user", { core: client, afterResend: true });

    assert.deepEqual(pageShapes(), [
      { items: 1000, lastPage: false, afterResend: true },
      { items: 1, lastPage: true, afterResend: false },
    ]);
    assert.equal(new Set(core.reconcilePages().map(({ body }) => body.run_id)).size, 1);
    assert.equal(differences.missing.length, 1001);
  });
});
