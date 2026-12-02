import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  assertValidKhenEtfiRef,
  classCohortRef,
  groupCohortRef,
  personRef,
  serviceCohortRef,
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
