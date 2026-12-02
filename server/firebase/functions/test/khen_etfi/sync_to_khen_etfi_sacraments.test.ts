import assert from "node:assert/strict";
import { after, before, beforeEach, describe, it } from "node:test";
import { ensureStudyYearsAndPersonTypesExist, runSql } from "../support/local_hasura";
import {
  khenEtfiAccount,
  recordSacramentDay,
  rowWhere,
  seedPersonInFamily,
  seedUserAccount,
} from "../support/khen_etfi_seeds";
import {
  KhenEtfiTestEnvironment,
  hasuraEventOf,
  latestHasuraEventRecordedFor,
  postToSyncToKhenEtfi,
  startKhenEtfiTestEnvironment,
} from "../support/khen_etfi_webhook";

const RECORDED_AT = "2026-11-21T09:00:00.123456";

type SacramentTable = "history.confession_history" | "history.kodas_history";

function sacramentsPath(personId: string): string {
  return `/v1/integration/people/${personId}/sacraments`;
}

describe("syncToKhenEtfi for confession and communion dates", () => {
  let environment: KhenEtfiTestEnvironment;
  let recordedBy: string;

  before(async () => {
    environment = await startKhenEtfiTestEnvironment();
    await ensureStudyYearsAndPersonTypesExist();
    recordedBy = (await seedUserAccount({ approved: true })).uid;
  });

  after(() => environment.restore());

  beforeEach(() => {
    environment.core.received.length = 0;
    environment.core.answerWith(null);
  });

  async function recordAndPostInsert(
    qualifiedTable: SacramentTable,
    personId: string,
    day: string,
    recordedByUid = recordedBy,
  ) {
    const rowId = await recordSacramentDay(qualifiedTable, personId, day, recordedByUid);
    const row = await rowWhere(qualifiedTable, `id = '${rowId}'`);
    const insertEvent = await latestHasuraEventRecordedFor({
      qualifiedTable,
      op: "INSERT",
      rowId,
      createdAt: RECORDED_AT,
    });

    return { row, status: await postToSyncToKhenEtfi(insertEvent) };
  }

  it("sends a recorded confession date to the person's sacraments", async () => {
    const personId = await seedPersonInFamily();

    const { status } = await recordAndPostInsert("history.confession_history", personId, "2026-11-20");

    assert.equal(status, 200);
    assert.deepEqual(environment.core.acceptedBodiesPutTo(sacramentsPath(personId)), [
      { sacraments: [{ kind: "confession", date: "2026-11-20" }] },
    ]);
  });

  it("sends a recorded communion date as communion", async () => {
    const personId = await seedPersonInFamily();

    await recordAndPostInsert("history.kodas_history", personId, "2026-11-22");

    assert.deepEqual(environment.core.acceptedBodiesPutTo(sacramentsPath(personId)), [
      { sacraments: [{ kind: "communion", date: "2026-11-22" }] },
    ]);
  });

  it("answers 200 when the Core keeps the date for a person it does not hold yet", async () => {
    environment.core.answerWith({ status: 202, body: { added: 0, waiting: true } });

    const { status } = await recordAndPostInsert(
      "history.confession_history",
      await seedPersonInFamily(),
      "2026-11-20",
    );

    assert.equal(status, 200);
  });

  it("sends nothing when a date is deleted, since the Core never deletes dates", async () => {
    const personId = await seedPersonInFamily();
    const { row } = await recordAndPostInsert("history.confession_history", personId, "2026-11-20");
    environment.core.received.length = 0;

    await runSql(`delete from history.confession_history where id = '${row.id}';`);
    const status = await postToSyncToKhenEtfi(hasuraEventOf({
      qualifiedTable: "history.confession_history",
      op: "DELETE",
      oldRow: row,
      createdAt: RECORDED_AT,
    }));

    assert.equal(status, 200);
    assert.deepEqual(environment.core.received, []);
  });

  it("sends nothing back for a date the Khen Etfi account recorded", async () => {
    const personId = await seedPersonInFamily();
    const { uid: accountUid } = await khenEtfiAccount();

    for (const qualifiedTable of ["history.confession_history", "history.kodas_history"] as const) {
      const { status } = await recordAndPostInsert(qualifiedTable, personId, "2026-11-20", accountUid);

      assert.equal(status, 200);
    }
    assert.deepEqual(environment.core.received, []);
  });
});
