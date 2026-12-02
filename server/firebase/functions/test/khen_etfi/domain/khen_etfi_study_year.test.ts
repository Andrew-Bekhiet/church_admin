import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  khenEtfiStudyYearOf,
  khenEtfiStudyYearOfRange,
} from "../../../src/khen_etfi/domain/khen_etfi_study_year";

const SEEDED_STUDY_YEAR_ORDERS_FROM_FIRST_PRIMARY_TO_FIFTH_UNIVERSITY = [
  1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17,
];

describe("khenEtfiStudyYearOf", () => {
  it("keeps every school and university year from first primary to fifth university", () => {
    assert.deepEqual(
      SEEDED_STUDY_YEAR_ORDERS_FROM_FIRST_PRIMARY_TO_FIFTH_UNIVERSITY.map(
        khenEtfiStudyYearOf,
      ),
      SEEDED_STUDY_YEAR_ORDERS_FROM_FIRST_PRIMARY_TO_FIFTH_UNIVERSITY,
    );
  });

  it("has no Core year for baby classes and KG", () => {
    assert.deepEqual([-4, -3, -2, -1, 0].map(khenEtfiStudyYearOf), [
      null,
      null,
      null,
      null,
      null,
    ]);
  });

  it("has no Core year when the study year is unknown", () => {
    assert.equal(khenEtfiStudyYearOf(null), null);
  });

  it("has no Core year past the Core's last university year", () => {
    assert.equal(khenEtfiStudyYearOf(19), null);
  });
});

describe("khenEtfiStudyYearOfRange", () => {
  it("is that year for a range of a single year", () => {
    assert.equal(khenEtfiStudyYearOfRange(4, 4), 4);
  });

  it("is null for a range of several years", () => {
    assert.equal(khenEtfiStudyYearOfRange(4, 6), null);
  });

  it("is null for a single KG year", () => {
    assert.equal(khenEtfiStudyYearOfRange(0, 0), null);
  });

  it("is null when there is no range", () => {
    assert.equal(khenEtfiStudyYearOfRange(null, null), null);
  });
});
