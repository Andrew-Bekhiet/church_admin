import assert from "node:assert/strict";
import { after, before, beforeEach, describe, it } from "node:test";
import {
  ensureStudyYearsAndPersonTypesExist,
  hardDeleteRow,
  seedFamily,
  seedFamilyContact,
  seedOwnContact,
  seedPerson,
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
const NEW_PHONE = "+201044444444";
const CHANGED_AT = "2026-11-22T10:30:00.654321";

function phonesPutTo(
  environment: KhenEtfiTestEnvironment,
  personId: string,
): unknown[] {
  return environment.core.acceptedBodiesPutTo(personPath(personId))
    .map((body) => (body as { phones: unknown }).phones);
}

interface FamilyWithFatherAndChild {
  familyId: string;
  fatherId: string;
  childId: string;
}

async function seedFamilyWithFatherAndChild(): Promise<FamilyWithFatherAndChild> {
  const familyId = await seedFamily();
  const fatherId = await seedPerson({ familyId, personTypeName: "أب" });
  await seedOwnContact(fatherId, FATHER_PHONE);
  const childId = await seedPerson({ familyId, personTypeName: "ابن" });

  return { familyId, fatherId, childId };
}

describe("syncToKhenEtfi for public.contacts", () => {
  let environment: KhenEtfiTestEnvironment;

  before(async () => {
    environment = await startKhenEtfiTestEnvironment();
    await ensureStudyYearsAndPersonTypesExist();
  });

  after(() => environment.restore());

  beforeEach(() => {
    environment.core.received.length = 0;
  });

  async function postContactsEvent(
    op: "INSERT" | "DELETE",
    contactRow: Record<string, unknown>,
  ): Promise<number> {
    return postToSyncToKhenEtfi(hasuraEventOf({
      qualifiedTable: "public.contacts",
      op,
      ...(op === "INSERT" ? { newRow: contactRow } : { oldRow: contactRow }),
      createdAt: CHANGED_AT,
    }));
  }

  it("resends only the person whose own phone was added", async () => {
    const { childId } = await seedFamilyWithFatherAndChild();
    const contactId = await seedOwnContact(childId, NEW_PHONE);

    await postContactsEvent("INSERT", await tableRowOf("public.contacts", contactId));

    assert.deepEqual(environment.core.received.map((request) => request.path), [
      personPath(childId),
    ]);
    assert.deepEqual(phonesPutTo(environment, childId), [
      { self: [NEW_PHONE], father: [FATHER_PHONE], mother: [] },
    ]);
  });

  it("resends every family member when a family-level phone is added", async () => {
    const { familyId, fatherId, childId } = await seedFamilyWithFatherAndChild();
    const contactId = await seedFamilyContact(familyId, "أم", NEW_PHONE);

    await postContactsEvent("INSERT", await tableRowOf("public.contacts", contactId));

    assert.deepEqual(phonesPutTo(environment, childId), [
      { self: [], father: [FATHER_PHONE], mother: [NEW_PHONE] },
    ]);
    assert.deepEqual(phonesPutTo(environment, fatherId), [
      { self: [FATHER_PHONE], father: [], mother: [NEW_PHONE] },
    ]);
  });

  it("resends the father and his family when the father's own phone is added", async () => {
    const { fatherId, childId } = await seedFamilyWithFatherAndChild();
    const contactId = await seedOwnContact(fatherId, NEW_PHONE);

    await postContactsEvent("INSERT", await tableRowOf("public.contacts", contactId));

    assert.deepEqual(phonesPutTo(environment, fatherId), [
      { self: [FATHER_PHONE, NEW_PHONE], father: [], mother: [] },
    ]);
    assert.deepEqual(phonesPutTo(environment, childId), [
      { self: [], father: [FATHER_PHONE, NEW_PHONE], mother: [] },
    ]);
  });

  it("resends the person without a phone that was removed", async () => {
    const { childId } = await seedFamilyWithFatherAndChild();
    const contactId = await seedOwnContact(childId, NEW_PHONE);
    const contactRow = await tableRowOf("public.contacts", contactId);
    await hardDeleteRow("public.contacts", contactId);

    await postContactsEvent("DELETE", contactRow);

    assert.deepEqual(phonesPutTo(environment, childId), [
      { self: [], father: [FATHER_PHONE], mother: [] },
    ]);
  });

  it("sends nothing for a phone deleted with its hard-deleted owner", async () => {
    const { childId } = await seedFamilyWithFatherAndChild();
    const contactId = await seedOwnContact(childId, NEW_PHONE);
    const contactRow = await tableRowOf("public.contacts", contactId);
    await hardDeleteRow("public.persons", childId);

    const status = await postContactsEvent("DELETE", contactRow);

    assert.equal(status, 200);
    assert.deepEqual(environment.core.received, []);
  });
});
