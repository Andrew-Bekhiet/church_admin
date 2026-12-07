import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  KhenEtfiPersonRecord,
  khenEtfiGenderOf,
  khenEtfiPersonOf,
} from "../../../src/khen_etfi/domain/khen_etfi_person";

const PERSON_ID = "6f1c2a4e-0b7d-4c1e-9a55-3d2f7e8b9c01";
const FAMILY_ID = "2a4e6f1c-0b7d-4c1e-9a55-3d2f7e8b9c09";

function personRecord(
  overrides: Partial<KhenEtfiPersonRecord> = {},
): KhenEtfiPersonRecord {
  return {
    id: PERSON_ID,
    name: "مينا عادل فهيم",
    gender: true,
    birthdate: "2015-03-14",
    studyYear: 4,
    familyId: FAMILY_ID,
    isFamilyAdmin: false,
    deleted: false,
    ownContacts: [],
    familyAdminContacts: [],
    ...overrides,
  };
}

describe("khenEtfiGenderOf", () => {
  it("is male for true, female for false and null when unknown", () => {
    assert.deepEqual([true, false, null].map(khenEtfiGenderOf), [
      "male",
      "female",
      null,
    ]);
  });
});

describe("khenEtfiPersonOf", () => {
  it("sends the person's own fields keyed by the person's id", () => {
    assert.deepEqual(khenEtfiPersonOf(personRecord()), {
      ref: PERSON_ID,
      payload: {
        name: "مينا عادل فهيم",
        gender: "male",
        birth_date: "2015-03-14",
        study_year: 4,
        family_ref: FAMILY_ID,
        phones: { self: [], father: [], mother: [] },
      },
    });
  });

  it("sends a KG child without a study year and no family for a person without one", () => {
    const { payload } = khenEtfiPersonOf(
      personRecord({ studyYear: 0, familyId: null, birthdate: null }),
    );

    assert.deepEqual(
      [payload.study_year, payload.family_ref, payload.birth_date],
      [null, null, null],
    );
  });

  it("marks a deleted person as deleted", () => {
    assert.equal(
      khenEtfiPersonOf(personRecord({ deleted: true })).payload.deleted,
      true,
    );
  });

  it("cuts a name longer than 200 characters to 200", () => {
    assert.equal(
      khenEtfiPersonOf(personRecord({ name: "م".repeat(201) })).payload.name,
      "م".repeat(200),
    );
  });

  it("lists the person's own phones main phone first, then oldest first", () => {
    const { payload } = khenEtfiPersonOf(personRecord({
      ownContacts: [
        {
          id: "c3",
          phone: "+201000000003",
          isMainPhone: false,
          createdAt: "2026-01-03T00:00:00+00:00",
        },
        {
          id: "c1",
          phone: "+201000000001",
          isMainPhone: false,
          createdAt: "2026-01-01T00:00:00+00:00",
        },
        {
          id: "c2",
          phone: "+201000000002",
          isMainPhone: true,
          createdAt: "2026-01-02T00:00:00+00:00",
        },
      ],
    }));

    assert.deepEqual(payload.phones.self, [
      "+201000000002",
      "+201000000001",
      "+201000000003",
    ]);
  });

  it("puts the father's and the mother's family phones in their own lists once each", () => {
    const sameTime = "2026-01-01T00:00:00+00:00";
    const { payload } = khenEtfiPersonOf(personRecord({
      familyAdminContacts: [
        {
          id: "f2",
          phone: "+201100000002",
          isMainPhone: false,
          createdAt: sameTime,
          personTypeName: "أب",
        },
        {
          id: "f1",
          phone: "+201100000001",
          isMainPhone: false,
          createdAt: sameTime,
          personTypeName: "أب",
        },
        {
          id: "f3",
          phone: "+201100000001",
          isMainPhone: false,
          createdAt: sameTime,
          personTypeName: "أب",
        },
        {
          id: "m1",
          phone: "+201200000001",
          isMainPhone: true,
          createdAt: sameTime,
          personTypeName: "أم",
        },
        {
          id: "g1",
          phone: "+201300000001",
          isMainPhone: true,
          createdAt: sameTime,
          personTypeName: "جد",
        },
      ],
    }));

    assert.deepEqual(payload.phones, {
      self: [],
      father: ["+201100000001", "+201100000002"],
      mother: ["+201200000001"],
    });
  });

  it("sends a parent's own record without the other parent's phones", () => {
    const { payload } = khenEtfiPersonOf(personRecord({
      isFamilyAdmin: true,
      ownContacts: [{
        id: "f1",
        phone: "+201100000001",
        isMainPhone: true,
        createdAt: "2026-01-01T00:00:00+00:00",
      }],
      familyAdminContacts: [{
        id: "m1",
        phone: "+201200000001",
        isMainPhone: true,
        createdAt: "2026-01-01T00:00:00+00:00",
        personTypeName: "أم",
      }],
    }));

    assert.deepEqual(payload.phones, {
      self: ["+201100000001"],
      father: [],
      mother: [],
    });
  });
});
