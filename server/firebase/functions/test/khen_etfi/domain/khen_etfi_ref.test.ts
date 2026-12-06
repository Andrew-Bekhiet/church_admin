import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  assertValidKhenEtfiRef,
  churchWideAssignmentOfRef,
  churchWideServantAssignmentRef,
  classCohortRef,
  groupCohortRef,
  isValidKhenEtfiRef,
  membershipRef,
  permissionIdOfServantAssignmentRef,
  personRef,
  priestAssignmentRef,
  servantAssignmentRef,
  serviceCohortRef,
  userRef,
} from "../../../src/khen_etfi/domain/khen_etfi_ref";

const PERSON_ID = "6f1c2a4e-0b7d-4c1e-9a55-3d2f7e8b9c01";

describe("Khen Etfi refs", () => {
  it("is the person's id for a person", () => {
    assert.equal(personRef(PERSON_ID), PERSON_ID);
  });

  it("prefixes each cohort kind so a service, group and class never share a ref", () => {
    assert.deepEqual(
      [
        serviceCohortRef(PERSON_ID),
        groupCohortRef(PERSON_ID),
        classCohortRef(PERSON_ID),
      ],
      [`svc:${PERSON_ID}`, `grp:${PERSON_ID}`, `cls:${PERSON_ID}`],
    );
  });

  it("is the Firebase uid for a user", () => {
    assert.equal(userRef("k2Jd9sQx0aT1"), "k2Jd9sQx0aT1");
  });

  it("joins the cohort's ref and the person's id for a membership", () => {
    assert.equal(
      membershipRef(classCohortRef(PERSON_ID), PERSON_ID),
      `m:cls:${PERSON_ID}:${PERSON_ID}`,
    );
  });

  it("prefixes the permission id for a servant assignment", () => {
    assert.equal(servantAssignmentRef(PERSON_ID), `s:${PERSON_ID}`);
  });

  it("reads the user and the cohort back from a church-wide assignment's ref", () => {
    assert.deepEqual(
      [
        churchWideAssignmentOfRef(priestAssignmentRef(PERSON_ID)),
        churchWideAssignmentOfRef(churchWideServantAssignmentRef(PERSON_ID, groupCohortRef(PERSON_ID))),
        churchWideAssignmentOfRef(servantAssignmentRef(PERSON_ID)),
      ],
      [
        { uid: PERSON_ID, cohortRef: null },
        { uid: PERSON_ID, cohortRef: `grp:${PERSON_ID}` },
        null,
      ],
    );
  });

  it("tells a valid ref from an invalid one without throwing", () => {
    assert.deepEqual(
      [isValidKhenEtfiRef("k2Jd9sQx0aT1"), isValidKhenEtfiRef("has space")],
      [true, false],
    );
  });

  it("accepts letters, digits and _ . : - up to 128 characters", () => {
    const longestRef = "a".repeat(128);

    assert.equal(assertValidKhenEtfiRef("m:cls:A_b.c-9"), "m:cls:A_b.c-9");
    assert.equal(assertValidKhenEtfiRef(longestRef), longestRef);
  });

  for (const invalidRef of ["", "a".repeat(129), "has space", "slash/ref", "عربي"]) {
    it(`rejects ${JSON.stringify(invalidRef.slice(0, 20))}`, () => {
      assert.throws(() => assertValidKhenEtfiRef(invalidRef), RangeError);
    });
  }
});

describe("permissionIdOfServantAssignmentRef", () => {
  it("reads the permission id back from a servant assignment ref", () => {
    assert.equal(permissionIdOfServantAssignmentRef(servantAssignmentRef("p-1")), "p-1");
  });

  it("reads nothing from a membership ref", () => {
    assert.equal(permissionIdOfServantAssignmentRef(membershipRef("svc:1", "p-1")), null);
  });
});
