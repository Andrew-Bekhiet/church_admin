import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { after, afterEach, before, describe, it, mock } from "node:test";
import { ensureStudyYearsAndPersonTypesExist, runSql, softDeletePerson } from "../support/local_hasura";
import {
  khenEtfiAccount,
  recordSacramentDay,
  seedPersonInFamily,
  seedUserAccount,
} from "../support/khen_etfi_seeds";
import {
  configureCoreEventsSecret,
  coreEventOf,
  postSignedCoreEvent,
  sacramentDaysOf,
  storedCoreEventOf,
} from "../support/khen_etfi_core_events";

describe("coreEvents for sacrament.recorded", () => {
  let restoreSecret: () => void;
  let accountUid: string;

  before(async () => {
    restoreSecret = configureCoreEventsSecret();
    await ensureStudyYearsAndPersonTypesExist();
    accountUid = (await khenEtfiAccount()).uid;
  });

  after(() => restoreSecret());

  afterEach(() => mock.restoreAll());

  function sacramentEventOf(personRef: string, kind: string, date: string) {
    return coreEventOf("sacrament.recorded", { person_ref: personRef, kind, date });
  }

  it("adds a confession to the person's history, recorded by the Khen Etfi account", async () => {
    const personId = await seedPersonInFamily();
    const event = sacramentEventOf(personId, "confession", "2026-11-20");

    const status = await postSignedCoreEvent(event);

    assert.equal(status, 200);
    assert.deepEqual(await sacramentDaysOf("history.confession_history", personId), [
      { day: "2026-11-20", recordedBy: accountUid },
    ]);
    assert.equal((await storedCoreEventOf(event.id))?.applied, true);
  });

  it("adds a communion to the person's communion history", async () => {
    const personId = await seedPersonInFamily();

    await postSignedCoreEvent(sacramentEventOf(personId, "communion", "2026-11-22"));

    assert.deepEqual(await sacramentDaysOf("history.kodas_history", personId), [
      { day: "2026-11-22", recordedBy: accountUid },
    ]);
    assert.deepEqual(await sacramentDaysOf("history.confession_history", personId), []);
  });

  it("keeps the confession a servant already recorded for that day and adds no second one", async () => {
    const personId = await seedPersonInFamily();
    const servant = await seedUserAccount({ approved: true });
    await recordSacramentDay("history.confession_history", personId, "2026-11-20", servant.uid);

    const status = await postSignedCoreEvent(sacramentEventOf(personId, "confession", "2026-11-20"));

    assert.equal(status, 200);
    assert.deepEqual(await sacramentDaysOf("history.confession_history", personId), [
      { day: "2026-11-20", recordedBy: servant.uid },
    ]);
  });

  it("answers 200 to a repeated message id and changes nothing", async () => {
    const personId = await seedPersonInFamily();
    const event = sacramentEventOf(personId, "confession", "2026-11-20");
    await postSignedCoreEvent(event);
    await runSql(`delete from history.confession_history where person_id = '${personId}';`);

    const status = await postSignedCoreEvent(event);

    assert.equal(status, 200);
    assert.deepEqual(await sacramentDaysOf("history.confession_history", personId), []);
  });

  it("answers 200 and records nothing for a person we do not hold or no longer hold", async () => {
    const softDeletedPersonId = await seedPersonInFamily();
    await softDeletePerson(softDeletedPersonId);

    for (const personRef of [randomUUID(), "core:0193b1c2", softDeletedPersonId]) {
      const event = sacramentEventOf(personRef, "confession", "2026-11-20");

      assert.equal(await postSignedCoreEvent(event), 200);
      assert.equal(await storedCoreEventOf(event.id), undefined);
    }
    assert.deepEqual(await sacramentDaysOf("history.confession_history", softDeletedPersonId), []);
  });

  it("answers 400 and records nothing for a kind other than confession or communion", async () => {
    mock.method(console, "error", () => undefined);
    const personId = await seedPersonInFamily();
    const event = sacramentEventOf(personId, "baptism", "2026-11-20");

    assert.equal(await postSignedCoreEvent(event), 400);
    assert.equal(await storedCoreEventOf(event.id), undefined);
  });
});
