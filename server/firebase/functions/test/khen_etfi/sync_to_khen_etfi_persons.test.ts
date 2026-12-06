import assert from "node:assert/strict";
import { after, afterEach, before, beforeEach, describe, it, mock } from "node:test";
import {
  ensureStudyYearsAndPersonTypesExist,
  hardDeleteRow,
  runSql,
  seedFamily,
  seedFamilyContact,
  seedOwnContact,
  seedPerson,
  softDeleteRow,
  tableRowOf,
} from "../support/local_hasura";
import {
  KhenEtfiTestEnvironment,
  hasuraEventOf,
  postToSyncToKhenEtfi,
  startKhenEtfiTestEnvironment,
} from "../support/khen_etfi_webhook";
import { personPath } from "../support/fake_khen_etfi_core";

const FATHER_PHONE = "+201011111111";
const MOTHER_PHONE = "+201022222222";
const CHILD_PHONE = "+201033333333";
const GUARDIAN_PHONE = "+201055555555";
const INSERTED_AT = "2026-11-21T09:00:00.123456";
const CHANGED_AT = "2026-11-22T10:30:00.654321";

interface SeededFamily {
  familyId: string;
  fatherId: string;
  childId: string;
}

async function seedFamilyWithFatherMotherPhoneAndChild(): Promise<SeededFamily> {
  const familyId = await seedFamily();
  const fatherId = await seedPerson({
    name: "عادل فهيم",
    familyId,
    personTypeName: "أب",
  });
  await seedOwnContact(fatherId, FATHER_PHONE);
  await seedFamilyContact(familyId, "أم", MOTHER_PHONE);
  const childId = await seedPerson({
    name: "مينا عادل فهيم",
    gender: true,
    birthdate: "2015-03-14",
    studyYear: 4,
    familyId,
    personTypeName: "ابن",
  });
  await seedOwnContact(childId, CHILD_PHONE, true);

  return { familyId, fatherId, childId };
}

describe("syncToKhenEtfi for public.persons", () => {
  let environment: KhenEtfiTestEnvironment;

  before(async () => {
    environment = await startKhenEtfiTestEnvironment();
    await ensureStudyYearsAndPersonTypesExist();
  });

  after(() => environment.restore());

  beforeEach(() => {
    environment.core.received.length = 0;
  });

  afterEach(() => mock.restoreAll());

  async function postPersonsEvent(
    op: "INSERT" | "UPDATE" | "DELETE",
    rows: { oldRow?: Record<string, unknown>; newRow?: Record<string, unknown> },
    createdAt: string,
  ): Promise<number> {
    return postToSyncToKhenEtfi(
      hasuraEventOf({ qualifiedTable: "public.persons", op, ...rows, createdAt }),
    );
  }

  it("sends a new person with own and family phones at the time of the change", async () => {
    const { familyId, childId } = await seedFamilyWithFatherMotherPhoneAndChild();

    const status = await postPersonsEvent(
      "INSERT",
      { newRow: await tableRowOf("public.persons", childId) },
      INSERTED_AT,
    );

    assert.equal(status, 200);
    assert.deepEqual(environment.core.received.map((request) => request.path), [
      personPath(childId),
    ]);
    assert.deepEqual(environment.core.acceptedBodiesPutTo(personPath(childId)), [{
      name: "مينا عادل فهيم",
      gender: "male",
      birth_date: "2015-03-14",
      study_year: 4,
      family_ref: familyId,
      phones: {
        self: [CHILD_PHONE],
        father: [FATHER_PHONE],
        mother: [MOTHER_PHONE],
      },
      updated_at: "2026-11-21T09:00:00.123Z",
    }]);
  });

  it("sends a father's own record without the mother's phones", async () => {
    const { fatherId } = await seedFamilyWithFatherMotherPhoneAndChild();

    await postPersonsEvent(
      "INSERT",
      { newRow: await tableRowOf("public.persons", fatherId) },
      INSERTED_AT,
    );

    assert.deepEqual(
      (environment.core.acceptedBodiesPutTo(personPath(fatherId))[0] as { phones: unknown })
        .phones,
      { self: [FATHER_PHONE], father: [], mother: [] },
    );
  });

  it("warns with ids only about a family-admin phone that is neither the father's nor the mother's", async () => {
    const warned = mock.method(console, "warn", () => undefined);
    await runSql(
      `insert into public.person_types (name, "order", is_family_admin, is_hidden)
       values ('ولي أمر', 7, true, false) on conflict do nothing;`,
    );
    const familyId = await seedFamily();
    const guardianContactId = await seedFamilyContact(familyId, "ولي أمر", GUARDIAN_PHONE);
    const childId = await seedPerson({ familyId, personTypeName: "ابن" });

    await postPersonsEvent(
      "INSERT",
      { newRow: await tableRowOf("public.persons", childId) },
      INSERTED_AT,
    );

    const warningText = JSON.stringify(warned.mock.calls.map((call) => call.arguments));
    assert.ok(warningText.includes(childId), "the warning names the person");
    assert.ok(warningText.includes(guardianContactId), "the warning names the contact");
    assert.equal(warningText.includes(GUARDIAN_PHONE), false);
  });

  it("gets a KG 1 child into the Core without a study year", async () => {
    const kgChildId = await seedPerson({ studyYear: -1, familyId: await seedFamily() });

    await postPersonsEvent(
      "INSERT",
      { newRow: await tableRowOf("public.persons", kgChildId) },
      INSERTED_AT,
    );

    assert.deepEqual(
      environment.core.acceptedBodiesPutTo(personPath(kgChildId))
        .map((body) => (body as { study_year: unknown }).study_year),
      [null],
    );
  });

  it("sends a soft-deleted person as deleted at the time of the deletion", async () => {
    const { childId } = await seedFamilyWithFatherMotherPhoneAndChild();
    const childRow = await tableRowOf("public.persons", childId);
    await postPersonsEvent("INSERT", { newRow: childRow }, INSERTED_AT);
    await softDeleteRow("public.persons", childId);

    await postPersonsEvent(
      "UPDATE",
      { oldRow: childRow, newRow: await tableRowOf("public.persons", childId) },
      CHANGED_AT,
    );

    const deletion = environment.core.acceptedBodiesPutTo(personPath(childId))[1];
    assert.deepEqual(
      [
        (deletion as { deleted?: boolean }).deleted,
        (deletion as { updated_at: string }).updated_at,
      ],
      [true, "2026-11-22T10:30:00.654Z"],
    );
  });

  it("sends a hard-deleted person as deleted at the time of the deletion", async () => {
    const { familyId, childId } = await seedFamilyWithFatherMotherPhoneAndChild();
    const childRow = await tableRowOf("public.persons", childId);
    await postPersonsEvent("INSERT", { newRow: childRow }, INSERTED_AT);
    await hardDeleteRow("public.persons", childId);

    await postPersonsEvent("DELETE", { oldRow: childRow }, CHANGED_AT);

    assert.deepEqual(environment.core.acceptedBodiesPutTo(personPath(childId))[1], {
      name: "مينا عادل فهيم",
      gender: "male",
      birth_date: "2015-03-14",
      study_year: 4,
      family_ref: familyId,
      phones: { self: [], father: [FATHER_PHONE], mother: [MOTHER_PHONE] },
      deleted: true,
      updated_at: "2026-11-22T10:30:00.654Z",
    });
  });

  it("resends the family without the father's phones when the father is deleted", async () => {
    const { fatherId, childId } = await seedFamilyWithFatherMotherPhoneAndChild();
    const fatherRow = await tableRowOf("public.persons", fatherId);
    await hardDeleteRow("public.persons", fatherId);

    await postPersonsEvent("DELETE", { oldRow: fatherRow }, CHANGED_AT);

    const [fatherDeletion] = environment.core.acceptedBodiesPutTo(personPath(fatherId)) as {
      deleted?: boolean;
      phones: unknown;
    }[];
    assert.deepEqual(
      [fatherDeletion.deleted, fatherDeletion.phones],
      [true, { self: [], father: [], mother: [] }],
    );
    assert.deepEqual(
      (environment.core.acceptedBodiesPutTo(personPath(childId))[0] as { phones: unknown })
        .phones,
      { self: [CHILD_PHONE], father: [], mother: [MOTHER_PHONE] },
    );
  });

  it("resends the family without the father's phones when the father moves to another family", async () => {
    const { fatherId, childId } = await seedFamilyWithFatherMotherPhoneAndChild();
    const fatherRow = await tableRowOf("public.persons", fatherId);
    const otherFamilyId = await seedFamily();
    await runSql(
      `update public.persons set family_id = '${otherFamilyId}' where id = '${fatherId}';`,
    );

    await postPersonsEvent(
      "UPDATE",
      { oldRow: fatherRow, newRow: await tableRowOf("public.persons", fatherId) },
      CHANGED_AT,
    );

    assert.equal(
      (environment.core.acceptedBodiesPutTo(personPath(fatherId))[0] as { family_ref: unknown })
        .family_ref,
      otherFamilyId,
    );
    assert.deepEqual(
      (environment.core.acceptedBodiesPutTo(personPath(childId))[0] as { phones: unknown })
        .phones,
      { self: [CHILD_PHONE], father: [], mother: [MOTHER_PHONE] },
    );
  });

  it("resends the family without the father's phones when the father is soft-deleted", async () => {
    const { fatherId, childId } = await seedFamilyWithFatherMotherPhoneAndChild();
    const fatherRow = await tableRowOf("public.persons", fatherId);
    await softDeleteRow("public.persons", fatherId);

    await postPersonsEvent(
      "UPDATE",
      { oldRow: fatherRow, newRow: await tableRowOf("public.persons", fatherId) },
      CHANGED_AT,
    );

    assert.deepEqual(
      (environment.core.acceptedBodiesPutTo(personPath(childId))[0] as { phones: unknown })
        .phones,
      { self: [CHILD_PHONE], father: [], mother: [MOTHER_PHONE] },
    );
  });

  it("does not resend the family when a child's own fields change", async () => {
    const { childId } = await seedFamilyWithFatherMotherPhoneAndChild();
    const childRow = await tableRowOf("public.persons", childId);
    await runSql(`update public.persons set name = 'مينا' where id = '${childId}';`);

    await postPersonsEvent(
      "UPDATE",
      { oldRow: childRow, newRow: await tableRowOf("public.persons", childId) },
      CHANGED_AT,
    );

    assert.deepEqual(environment.core.received.map((request) => request.path), [
      personPath(childId),
    ]);
  });
});
