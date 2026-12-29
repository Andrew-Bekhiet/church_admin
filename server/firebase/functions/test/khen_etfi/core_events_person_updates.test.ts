import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { afterAll, afterEach, beforeAll, describe, it, vi } from "vitest";
import {
  ensureStudyYearsAndPersonTypesExist,
  runSql,
  seedFamily,
  seedFamilyContact,
  seedOwnContact,
  seedPerson,
  seedService,
  softDeletePerson,
} from "../support/local_hasura";
import { khenEtfiBot, rowWhere, seedPersonInFamily, seedUserAccount } from "../support/khen_etfi_seeds";
import {
  configureCoreEventsSecret,
  coreEventOf,
  editorsOfPerson,
  ownContactsOf,
  postSignedCoreEvent,
  storedCoreEventOf,
  unclaimedFamilyContactsOf,
} from "../support/khen_etfi_core_events";

const OLD_PHONE = "+201000000001";
const OTHER_PHONE = "+201000000002";
const NEW_PHONE = "+201112345678";

async function seedPersonInServiceWithoutFamily(): Promise<string> {
  const personId = randomUUID();
  const serviceId = await seedService();

  await runSql(
    `insert into public.persons (id, name) values ('${personId}', 'person ${personId}');
     insert into public.persons_services (person_id, service_id) values ('${personId}', '${serviceId}');`,
  );

  return personId;
}

function personRowOf(personId: string) {
  return rowWhere("public.persons", `id = '${personId}'`);
}

describe("coreEvents for person.update_requested", () => {
  let restoreSecret: () => void;
  let approvingServant: { uid: string; authId: string };

  beforeAll(async () => {
    restoreSecret = configureCoreEventsSecret();
    await ensureStudyYearsAndPersonTypesExist();
    const servant = await seedUserAccount({ approved: true });
    approvingServant = { uid: servant.uid, authId: servant.authId! };
  });

  afterAll(() => restoreSecret());

  afterEach(() => vi.restoreAllMocks());

  function updateEventOf(
    personRef: string,
    changes: Record<string, unknown>,
    approvedByUid: string | null = approvingServant.authId,
  ) {
    return coreEventOf("person.update_requested", {
      person_ref: personRef,
      request_id: randomUUID(),
      approved_by_uid: approvedByUid,
      changes,
    });
  }

  it("applies the name, birth date, gender and study year", async () => {
    const personId = await seedPersonInFamily({ gender: true, studyYear: 4 });
    const name = `مينا ${randomUUID()}`;

    const status = await postSignedCoreEvent(updateEventOf(personId, {
      name,
      birth_date: "2015-03-14",
      gender: "female",
      study_year: 5,
    }));

    assert.equal(status, 200);
    const person = await personRowOf(personId);
    assert.deepEqual(
      [person.name, person.birthdate, person.gender, person.study_year_id],
      [name, "2015-03-14", false, 5],
    );
  });

  it("drops a study year we have no year for and applies the rest", async () => {
    vi.spyOn(console, "warn").mockImplementation(() => undefined);
    const personId = await seedPersonInFamily({ studyYear: 4 });

    await postSignedCoreEvent(updateEventOf(personId, { study_year: 18, gender: "female" }));

    const person = await personRowOf(personId);
    assert.deepEqual([person.study_year_id, person.gender], [4, false]);
  });

  it("records the edit as the approving servant, who needs no edit rights on the person", async () => {
    const personId = await seedPersonInFamily();

    await postSignedCoreEvent(updateEventOf(personId, { name: `name ${randomUUID()}` }));

    assert.deepEqual(await editorsOfPerson(personId), [approvingServant.uid]);
  });

  it("records the edit as the Khen Etfi bot when the approving servant is unknown or not named", async () => {
    const { uid: botUid } = await khenEtfiBot();

    for (const approvedByUid of ["an-auth-id-we-do-not-hold", null]) {
      const personId = await seedPersonInFamily();

      await postSignedCoreEvent(updateEventOf(personId, { name: `name ${randomUUID()}` }, approvedByUid));

      assert.deepEqual(await editorsOfPerson(personId), [botUid]);
    }
  });

  it("records a phone-only edit as the approving servant", async () => {
    const personId = await seedPersonInFamily();

    await postSignedCoreEvent(updateEventOf(personId, { phone: NEW_PHONE }));

    assert.deepEqual(await editorsOfPerson(personId), [approvingServant.uid]);
  });

  it("makes phone the person's main phone in place of the one it replaces", async () => {
    const personId = await seedPersonInFamily();
    await seedOwnContact(personId, OLD_PHONE, true);
    await seedOwnContact(personId, OTHER_PHONE);

    await postSignedCoreEvent(updateEventOf(personId, { phone: NEW_PHONE }));

    assert.deepEqual(await ownContactsOf(personId), [
      { phone: NEW_PHONE, isMainPhone: true },
      { phone: OTHER_PHONE, isMainPhone: false },
    ]);
  });

  it("makes a phone the person already has his main one", async () => {
    const personId = await seedPersonInFamily();
    await seedOwnContact(personId, OLD_PHONE, true);
    await seedOwnContact(personId, NEW_PHONE);

    await postSignedCoreEvent(updateEventOf(personId, { phone: NEW_PHONE }));

    assert.deepEqual(await ownContactsOf(personId), [{ phone: NEW_PHONE, isMainPhone: true }]);
  });

  it("adds father_phone to the father's own numbers, keeping his main one, when the father is a person in the family", async () => {
    const familyId = await seedFamily();
    const childId = await seedPerson({ familyId, personTypeName: "ابن" });
    const fatherId = await seedPerson({ familyId, personTypeName: "أب" });
    await seedOwnContact(fatherId, OLD_PHONE, true);
    await seedOwnContact(fatherId, OTHER_PHONE);

    await postSignedCoreEvent(updateEventOf(childId, { father_phone: NEW_PHONE }));

    assert.deepEqual(await ownContactsOf(fatherId), [
      { phone: OLD_PHONE, isMainPhone: true },
      { phone: OTHER_PHONE, isMainPhone: false },
      { phone: NEW_PHONE, isMainPhone: false },
    ]);
  });

  it("makes father_phone the main number of a father in the family who had none", async () => {
    const familyId = await seedFamily();
    const childId = await seedPerson({ familyId, personTypeName: "ابن" });
    const fatherId = await seedPerson({ familyId, personTypeName: "أب" });

    await postSignedCoreEvent(updateEventOf(childId, { father_phone: NEW_PHONE }));

    assert.deepEqual(await ownContactsOf(fatherId), [{ phone: NEW_PHONE, isMainPhone: true }]);
  });

  it("changes none of the father's numbers when he already has father_phone", async () => {
    const familyId = await seedFamily();
    const childId = await seedPerson({ familyId, personTypeName: "ابن" });
    const fatherId = await seedPerson({ familyId, personTypeName: "أب" });
    await seedOwnContact(fatherId, OLD_PHONE, true);
    await seedOwnContact(fatherId, NEW_PHONE);

    await postSignedCoreEvent(updateEventOf(childId, { father_phone: NEW_PHONE }));

    assert.deepEqual(await ownContactsOf(fatherId), [
      { phone: OLD_PHONE, isMainPhone: true },
      { phone: NEW_PHONE, isMainPhone: false },
    ]);
  });

  it("replaces the family's father number when no father is a person in it", async () => {
    const childId = await seedPersonInFamily({ personTypeName: "ابن" });
    const familyId = (await personRowOf(childId)).family_id as string;
    await seedFamilyContact(familyId, "أب", OLD_PHONE);

    await postSignedCoreEvent(updateEventOf(childId, { father_phone: NEW_PHONE }));

    assert.deepEqual(await unclaimedFamilyContactsOf(familyId, "أب"), [
      { phone: NEW_PHONE, isMainPhone: true },
    ]);
  });

  it("makes another of the family's father numbers its father number, and applies the rest", async () => {
    const childId = await seedPersonInFamily({ personTypeName: "ابن" });
    const familyId = (await personRowOf(childId)).family_id as string;
    await seedFamilyContact(familyId, "أب", OLD_PHONE);
    await seedFamilyContact(familyId, "أب", OTHER_PHONE);
    const name = `name ${randomUUID()}`;

    const status = await postSignedCoreEvent(updateEventOf(childId, { name, father_phone: OTHER_PHONE }));

    assert.equal(status, 200);
    assert.equal((await personRowOf(childId)).name, name);
    assert.deepEqual(await unclaimedFamilyContactsOf(familyId, "أب"), [
      { phone: OTHER_PHONE, isMainPhone: true },
    ]);
  });

  it("adds nothing to the mother when the family already lists mother_phone as a mother number no person holds", async () => {
    const familyId = await seedFamily();
    const childId = await seedPerson({ familyId, personTypeName: "ابن" });
    const motherId = await seedPerson({ familyId, personTypeName: "أم" });
    await seedPerson({ familyId, personTypeName: "أم" });
    await seedOwnContact(motherId, OLD_PHONE, true);
    await seedFamilyContact(familyId, "أم", NEW_PHONE);

    await postSignedCoreEvent(updateEventOf(childId, { mother_phone: NEW_PHONE }));

    assert.deepEqual(await ownContactsOf(motherId), [{ phone: OLD_PHONE, isMainPhone: true }]);
    assert.deepEqual(await unclaimedFamilyContactsOf(familyId, "أم"), [
      { phone: NEW_PHONE, isMainPhone: false },
    ]);
  });

  it("adds the mother's number to a family that had none", async () => {
    const childId = await seedPersonInFamily({ personTypeName: "ابن" });
    const familyId = (await personRowOf(childId)).family_id as string;

    await postSignedCoreEvent(updateEventOf(childId, { mother_phone: NEW_PHONE }));

    assert.deepEqual(await unclaimedFamilyContactsOf(familyId, "أم"), [
      { phone: NEW_PHONE, isMainPhone: true },
    ]);
  });

  it("clears every mother number of the family for a null mother_phone", async () => {
    const childId = await seedPersonInFamily({ personTypeName: "ابن" });
    const familyId = (await personRowOf(childId)).family_id as string;
    await seedFamilyContact(familyId, "أم", OLD_PHONE);
    await seedFamilyContact(familyId, "أم", OTHER_PHONE);
    await seedFamilyContact(familyId, "أب", NEW_PHONE);

    await postSignedCoreEvent(updateEventOf(childId, { mother_phone: null }));

    assert.deepEqual(await unclaimedFamilyContactsOf(familyId, "أم"), []);
    assert.deepEqual(await unclaimedFamilyContactsOf(familyId, "أب"), [
      { phone: NEW_PHONE, isMainPhone: false },
    ]);
  });

  it("keeps the mother's own numbers for a null mother_phone and warns naming the field", async () => {
    const warn = vi.spyOn(console, "warn").mockImplementation(() => undefined);
    const familyId = await seedFamily();
    const childId = await seedPerson({ familyId, personTypeName: "ابن" });
    const motherId = await seedPerson({ familyId, personTypeName: "أم" });
    await seedOwnContact(motherId, OLD_PHONE, true);

    await postSignedCoreEvent(updateEventOf(childId, { mother_phone: null }));

    const warnings = JSON.stringify(warn.mock.calls);
    assert.deepEqual(await ownContactsOf(motherId), [{ phone: OLD_PHONE, isMainPhone: true }]);
    assert.match(warnings, /mother_phone/);
    assert.ok(!warnings.includes(OLD_PHONE));
  });

  it("clears the family's mother numbers no person holds and keeps the mothers' own for a null mother_phone", async () => {
    vi.spyOn(console, "warn").mockImplementation(() => undefined);
    const familyId = await seedFamily();
    const childId = await seedPerson({ familyId, personTypeName: "ابن" });
    const motherId = await seedPerson({ familyId, personTypeName: "أم" });
    await seedPerson({ familyId, personTypeName: "أم" });
    await seedOwnContact(motherId, OLD_PHONE, true);
    await seedFamilyContact(familyId, "أم", OTHER_PHONE);

    await postSignedCoreEvent(updateEventOf(childId, { mother_phone: null }));

    assert.deepEqual(await unclaimedFamilyContactsOf(familyId, "أم"), []);
    assert.deepEqual(await ownContactsOf(motherId), [{ phone: OLD_PHONE, isMainPhone: true }]);
  });

  it("drops a parent's number for a person without a family, and a phone that is not E.164, and applies the rest", async () => {
    vi.spyOn(console, "warn").mockImplementation(() => undefined);
    const personId = await seedPersonInServiceWithoutFamily();
    const name = `name ${randomUUID()}`;

    const status = await postSignedCoreEvent(
      updateEventOf(personId, { name, father_phone: NEW_PHONE, phone: "01012345678" }),
    );

    assert.equal(status, 200);
    assert.equal((await personRowOf(personId)).name, name);
    assert.deepEqual(await ownContactsOf(personId), []);
  });

  it("keeps what a later approved edit set when an older edit arrives after it, and applies the rest", async () => {
    const personId = await seedPersonInFamily({ gender: true });
    const laterName = `later ${randomUUID()}`;
    const laterEdit = { ...updateEventOf(personId, { name: laterName }), occurred_at: "2026-12-02T10:05:00.000Z" };
    const olderEdit = {
      ...updateEventOf(personId, { name: `older ${randomUUID()}`, gender: "female" }),
      occurred_at: "2026-12-02T10:00:00.000Z",
    };
    vi.spyOn(console, "warn").mockImplementation(() => undefined);
    await postSignedCoreEvent(laterEdit);

    const status = await postSignedCoreEvent(olderEdit);

    assert.equal(status, 200);
    const person = await personRowOf(personId);
    assert.deepEqual([person.name, person.gender], [laterName, false]);
  });

  it("answers 200 and changes nothing for a person we do not hold or no longer hold", async () => {
    const softDeletedPersonId = await seedPersonInFamily({ name: `kept ${randomUUID()}` });
    const keptName = (await personRowOf(softDeletedPersonId)).name;
    await softDeletePerson(softDeletedPersonId);

    for (const personRef of [randomUUID(), softDeletedPersonId]) {
      const event = updateEventOf(personRef, { name: `name ${randomUUID()}` });

      assert.equal(await postSignedCoreEvent(event), 200);
      assert.equal(await storedCoreEventOf(event.id), undefined);
    }
    assert.equal((await personRowOf(softDeletedPersonId)).name, keptName);
  });

  it("answers 200 to a repeated message id and changes nothing", async () => {
    const personId = await seedPersonInFamily({ name: `before ${randomUUID()}` });
    const nameBefore = (await personRowOf(personId)).name;
    const event = updateEventOf(personId, { name: `after ${randomUUID()}` });
    await postSignedCoreEvent(event);
    await runSql(`update public.persons set name = '${nameBefore}' where id = '${personId}';`);

    const status = await postSignedCoreEvent(event);

    assert.equal(status, 200);
    assert.equal((await personRowOf(personId)).name, nameBefore);
    assert.deepEqual(await editorsOfPerson(personId), [approvingServant.uid]);
  });

  it("applies a message once when the Core delivers it twice at the same time", async () => {
    const personId = await seedPersonInFamily();
    const event = updateEventOf(personId, { name: `name ${randomUUID()}` });

    const statuses = await Promise.all([postSignedCoreEvent(event), postSignedCoreEvent(event)]);

    assert.deepEqual(statuses, [200, 200]);
    assert.deepEqual(await editorsOfPerson(personId), [approvingServant.uid]);
  });

  it("answers 500 and applies nothing when part of the change fails, then applies all of it on the retry", async ({ onTestFinished }) => {
    vi.spyOn(console, "error").mockImplementation(() => undefined);
    const personId = await seedPersonInFamily({ name: `before ${randomUUID()}` });
    const nameBefore = (await personRowOf(personId)).name;
    const nameAfter = `after ${randomUUID()}`;
    const event = updateEventOf(personId, { name: nameAfter, phone: NEW_PHONE });
    const dropRejection = () => runSql(
      "alter table public.contacts drop constraint if exists test_rejects_the_new_phone;",
    );
    onTestFinished(async () => {
      await dropRejection();
    });
    await runSql(
      `alter table public.contacts add constraint test_rejects_the_new_phone
       check (phone <> '${NEW_PHONE}') not valid;`,
    );

    const failedStatus = await postSignedCoreEvent(event);
    const nameAfterFailure = (await personRowOf(personId)).name;
    await dropRejection();
    const retriedStatus = await postSignedCoreEvent(event);

    assert.equal(failedStatus, 500);
    assert.equal(nameAfterFailure, nameBefore);
    assert.equal(retriedStatus, 200);
    assert.equal((await personRowOf(personId)).name, nameAfter);
    assert.deepEqual(await ownContactsOf(personId), [{ phone: NEW_PHONE, isMainPhone: true }]);
  });
});
