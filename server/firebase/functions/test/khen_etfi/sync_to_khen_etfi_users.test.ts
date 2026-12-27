import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { afterAll, afterEach, beforeAll, beforeEach, describe, it, vi } from "vitest";
import {
  ensureStudyYearsAndPersonTypesExist,
  runSql,
  tableRowOf,
} from "../support/local_hasura";
import {
  grantPermission,
  khenEtfiBot,
  linkPersonToUser,
  revokePermission,
  rowWhere,
  seedMaintenanceBotUser,
  seedPersonInFamily,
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

const INSERTED_AT = "2026-11-21T09:00:00.123456";
const CHANGED_AT = "2026-11-22T10:30:00.654321";
const INSERTED_UPDATED_AT = "2026-11-21T09:00:00.123Z";
const CHANGED_UPDATED_AT = "2026-11-22T10:30:00.654Z";

function userPath(authId: string | null): string {
  return `/v1/integration/users/${authId}`;
}

function usersDataRowOf(uid: string): Promise<Record<string, unknown>> {
  return rowWhere("auth.users_data", `uid = '${uid}'`);
}

describe("syncToKhenEtfi for users", () => {
  let environment: KhenEtfiTestEnvironment;

  beforeAll(async () => {
    environment = await startKhenEtfiTestEnvironment();
    await ensureStudyYearsAndPersonTypesExist();
  });

  afterAll(() => environment.restore());

  beforeEach(() => {
    environment.core.received.length = 0;
  });

  afterEach(() => vi.restoreAllMocks());

  function post(fixture: HasuraEventFixture): Promise<number> {
    return postToSyncToKhenEtfi(hasuraEventOf(fixture));
  }

  function userPaths(): string[] {
    return environment.core.received
      .map((request) => request.path)
      .filter((path) => path.startsWith("/v1/integration/users/"));
  }

  async function seedLinkedUser(approved: boolean) {
    const user = await seedUserAccount({ approved });
    const personId = await seedPersonInFamily();
    await linkPersonToUser(personId, user.uid);

    return { ...user, personId };
  }

  it("sends an approved user with his person, and neither his email nor admin", async () => {
    const { uid, authId, personId } = await seedLinkedUser(true);

    const status = await post({
      qualifiedTable: "auth.users_data",
      op: "INSERT",
      newRow: await usersDataRowOf(uid),
      createdAt: INSERTED_AT,
    });

    assert.equal(status, 200);
    assert.deepEqual(environment.core.acceptedBodiesPutTo(userPath(authId)), [
      { person_ref: personId, state: "approved", updated_at: INSERTED_UPDATED_AT },
    ]);
  });

  it("sends a user as pending, then approved when the approval is granted", async () => {
    const { uid, authId, personId } = await seedLinkedUser(false);
    await post({
      qualifiedTable: "auth.users_data",
      op: "INSERT",
      newRow: await usersDataRowOf(uid),
      createdAt: INSERTED_AT,
    });

    await grantPermission(uid, "approved");
    await post({
      qualifiedTable: "auth.users_permissions",
      op: "INSERT",
      newRow: { uid, permission: "approved" },
      createdAt: CHANGED_AT,
    });

    assert.deepEqual(environment.core.acceptedBodiesPutTo(userPath(authId)), [
      { person_ref: personId, state: "pending", updated_at: INSERTED_UPDATED_AT },
      { person_ref: personId, state: "approved", updated_at: CHANGED_UPDATED_AT },
    ]);
  });

  it("sends a user back to pending when the approval is taken away", async () => {
    const { uid, authId, personId } = await seedLinkedUser(true);

    await revokePermission(uid, "approved");
    await post({
      qualifiedTable: "auth.users_permissions",
      op: "DELETE",
      oldRow: { uid, permission: "approved" },
      createdAt: CHANGED_AT,
    });

    assert.deepEqual(environment.core.acceptedBodiesPutTo(userPath(authId)), [
      { person_ref: personId, state: "pending", updated_at: CHANGED_UPDATED_AT },
    ]);
  });

  it("sends a user back to pending when his approved row becomes another permission", async () => {
    const { uid, authId, personId } = await seedLinkedUser(true);

    await runSql(
      `update auth.users_permissions set permission = 'readAllData'
       where uid = '${uid}' and permission = 'approved';`,
    );
    await post({
      qualifiedTable: "auth.users_permissions",
      op: "UPDATE",
      oldRow: { uid, permission: "approved" },
      newRow: { uid, permission: "readAllData" },
      createdAt: CHANGED_AT,
    });

    assert.deepEqual(environment.core.acceptedBodiesPutTo(userPath(authId)), [
      { person_ref: personId, state: "pending", updated_at: CHANGED_UPDATED_AT },
    ]);
  });

  it("disables a user whose person is hard-deleted", async () => {
    const { uid, authId, personId } = await seedLinkedUser(true);
    await post({
      qualifiedTable: "auth.users_data",
      op: "INSERT",
      newRow: await usersDataRowOf(uid),
      createdAt: INSERTED_AT,
    });
    const personRow = await tableRowOf("public.persons", personId);

    await runSql(`delete from public.persons where id = '${personId}';`);
    await post({
      qualifiedTable: "public.persons",
      op: "DELETE",
      oldRow: personRow,
      createdAt: CHANGED_AT,
    });

    assert.deepEqual(environment.core.acceptedBodiesPutTo(userPath(authId))[1], {
      person_ref: personId,
      state: "disabled",
      updated_at: CHANGED_UPDATED_AT,
    });
  });

  it("sends nothing for a permission other than approved", async () => {
    const { uid } = await seedLinkedUser(true);

    await grantPermission(uid, "readAllData");
    const status = await post({
      qualifiedTable: "auth.users_permissions",
      op: "INSERT",
      newRow: { uid, permission: "readAllData" },
      createdAt: CHANGED_AT,
    });

    assert.equal(status, 200);
    assert.deepEqual(userPaths(), []);
  });

  it("never sends an automated account, even one linked to a person", async () => {
    const bot = await seedMaintenanceBotUser();
    const personId = await seedPersonInFamily();
    await runSql(`update public.persons set uid = null where uid = '${bot.uid}';`);
    await linkPersonToUser(personId, bot.uid);

    const status = await post({
      qualifiedTable: "auth.users_data",
      op: "UPDATE",
      oldRow: await usersDataRowOf(bot.uid),
      newRow: await usersDataRowOf(bot.uid),
      createdAt: CHANGED_AT,
    });

    assert.equal(status, 200);
    assert.deepEqual(userPaths(), []);
  });

  it("never sends the Khen Etfi bot, even linked to a person", async ({ onTestFinished }) => {
    const bot = await khenEtfiBot();
    const personId = await seedPersonInFamily({ name: "تحديثات من خين اتفي" });
    await linkPersonToUser(personId, bot.uid);
    onTestFinished(() => linkPersonToUser(personId, null));

    const status = await post({
      qualifiedTable: "auth.users_data",
      op: "UPDATE",
      oldRow: await usersDataRowOf(bot.uid),
      newRow: await usersDataRowOf(bot.uid),
      createdAt: CHANGED_AT,
    });

    assert.equal(status, 200);
    assert.deepEqual(userPaths(), []);
  });

  it("sends nothing for a user who has not signed up yet", async () => {
    const { uid } = await seedUserAccount({ approved: true, authId: null });
    await linkPersonToUser(await seedPersonInFamily(), uid);

    const status = await post({
      qualifiedTable: "auth.users_data",
      op: "INSERT",
      newRow: await usersDataRowOf(uid),
      createdAt: INSERTED_AT,
    });

    assert.equal(status, 200);
    assert.deepEqual(userPaths(), []);
  });

  it("sends a user once a person is linked, and disables him when the person is unlinked", async () => {
    const { uid, authId } = await seedUserAccount({ approved: true });
    const personId = await seedPersonInFamily();
    await post({
      qualifiedTable: "auth.users_data",
      op: "INSERT",
      newRow: await usersDataRowOf(uid),
      createdAt: INSERTED_AT,
    });
    const unlinkedPersonRow = await tableRowOf("public.persons", personId);

    await linkPersonToUser(personId, uid);
    const linkedPersonRow = await tableRowOf("public.persons", personId);
    await post({
      qualifiedTable: "public.persons",
      op: "UPDATE",
      oldRow: unlinkedPersonRow,
      newRow: linkedPersonRow,
      createdAt: INSERTED_AT,
    });
    await linkPersonToUser(personId, null);
    await post({
      qualifiedTable: "public.persons",
      op: "UPDATE",
      oldRow: linkedPersonRow,
      newRow: await tableRowOf("public.persons", personId),
      createdAt: CHANGED_AT,
    });

    assert.deepEqual(environment.core.acceptedBodiesPutTo(userPath(authId)), [
      { person_ref: personId, state: "approved", updated_at: INSERTED_UPDATED_AT },
      { person_ref: personId, state: "disabled", updated_at: CHANGED_UPDATED_AT },
    ]);
  });

  it("disables the old Firebase uid and sends the new one when auth_id changes", async () => {
    const { uid, authId: oldAuthId, personId } = await seedLinkedUser(true);
    const rowBefore = await usersDataRowOf(uid);
    await post({
      qualifiedTable: "auth.users_data",
      op: "INSERT",
      newRow: rowBefore,
      createdAt: INSERTED_AT,
    });
    environment.core.received.length = 0;
    const newAuthId = `auth-${randomUUID()}`;

    await runSql(`update auth.users_data set auth_id = '${newAuthId}' where uid = '${uid}';`);
    await postToSyncToKhenEtfi(await latestHasuraEventRecordedFor({
      qualifiedTable: "auth.users_data",
      op: "UPDATE",
      rowId: uid,
      rowIdColumn: "uid",
      createdAt: CHANGED_AT,
    }));

    assert.deepEqual(environment.core.acceptedBodiesPutTo(userPath(oldAuthId)), [
      { person_ref: personId, state: "disabled", updated_at: CHANGED_UPDATED_AT },
    ]);
    assert.deepEqual(environment.core.acceptedBodiesPutTo(userPath(newAuthId)), [
      { person_ref: personId, state: "approved", updated_at: CHANGED_UPDATED_AT },
    ]);
  });

  it("disables a deleted user", async () => {
    const { uid, authId, personId } = await seedLinkedUser(true);
    const row = await usersDataRowOf(uid);
    await post({
      qualifiedTable: "auth.users_data",
      op: "INSERT",
      newRow: row,
      createdAt: INSERTED_AT,
    });

    await runSql(`delete from auth.users_data where uid = '${uid}';`);
    await post({
      qualifiedTable: "auth.users_data",
      op: "DELETE",
      oldRow: row,
      createdAt: CHANGED_AT,
    });

    assert.deepEqual(environment.core.acceptedBodiesPutTo(userPath(authId)), [
      { person_ref: personId, state: "approved", updated_at: INSERTED_UPDATED_AT },
      { person_ref: personId, state: "disabled", updated_at: CHANGED_UPDATED_AT },
    ]);
  });

  it("answers 200 and sends nothing for an auth_id that cannot be a ref", async ({ onTestFinished }) => {
    vi.spyOn(console, "error").mockImplementation(() => undefined);
    const { uid } = await seedUserAccount({ approved: true, authId: `not a ref ${randomUUID()}` });
    const personId = await seedPersonInFamily();
    await linkPersonToUser(personId, uid);
    onTestFinished(() => linkPersonToUser(personId, null));

    const status = await post({
      qualifiedTable: "auth.users_data",
      op: "INSERT",
      newRow: await usersDataRowOf(uid),
      createdAt: INSERTED_AT,
    });

    assert.equal(status, 200);
    assert.deepEqual(userPaths(), []);
  });

  it("records no event for the Core when only a user's name or photo changes", async () => {
    const { uid } = await seedUserAccount({ approved: true });

    await runSql(
      `update auth.users_data set name = 'مينا ${uid}', photo_updated_at = now() where uid = '${uid}';`,
    );

    assert.deepEqual(
      await hasuraEventsRecordedFor({
        qualifiedTable: "auth.users_data",
        op: "UPDATE",
        rowId: uid,
        rowIdColumn: "uid",
      }),
      [],
    );
  });

  it("keeps a user's name and email out of the event Hasura records", async () => {
    const { uid } = await seedUserAccount({ approved: true });

    await runSql(
      `update auth.users_data set name = 'مينا ${uid}', auth_id = 'auth-${randomUUID()}' where uid = '${uid}';`,
    );

    const [{ event }] = await hasuraEventsRecordedFor({
      qualifiedTable: "auth.users_data",
      op: "UPDATE",
      rowId: uid,
      rowIdColumn: "uid",
    });
    assert.doesNotMatch(JSON.stringify(event.data), new RegExp(`مينا|${uid}@test.local`));
  });
});
