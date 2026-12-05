import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  khenEtfiStudyYearOf,
  khenEtfiStudyYearOfSingleYearRange,
} from "../../../src/khen_etfi/domain/khen_etfi_study_year";

const STUDY_YEAR_ORDERS_FROM_FIRST_PRIMARY_TO_THE_CORES_LAST_YEAR = [
  1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18,
];
const BABY_CLASS_AND_KG_STUDY_YEAR_ORDERS = [-4, -3, -2, -1, 0];

describe("khenEtfiStudyYearOf", () => {
  it("keeps every school and university year up to the Core's last year", () => {
    assert.deepEqual(
      STUDY_YEAR_ORDERS_FROM_FIRST_PRIMARY_TO_THE_CORES_LAST_YEAR.map(
        khenEtfiStudyYearOf,
      ),
      STUDY_YEAR_ORDERS_FROM_FIRST_PRIMARY_TO_THE_CORES_LAST_YEAR,
    );
  });

  it("keeps the baby class and KG years as our order", () => {
    assert.deepEqual(
      BABY_CLASS_AND_KG_STUDY_YEAR_ORDERS.map(khenEtfiStudyYearOf),
      BABY_CLASS_AND_KG_STUDY_YEAR_ORDERS,
    );
  });

  it("has no Core year when the study year is unknown", () => {
    assert.equal(khenEtfiStudyYearOf(null), null);
  });

  it("has no Core year past the Core's last year", () => {
    assert.equal(khenEtfiStudyYearOf(19), null);
  });
});

describe("khenEtfiStudyYearOfSingleYearRange", () => {
  it("is that year for a range of a single year", () => {
    assert.equal(khenEtfiStudyYearOfSingleYearRange(4, 4), 4);
  });

  it("is the KG year for a range of a single KG year", () => {
    assert.equal(khenEtfiStudyYearOfSingleYearRange(0, 0), 0);
  });

  it("is null for a range of several years", () => {
    assert.equal(khenEtfiStudyYearOfSingleYearRange(-1, 0), null);
  });

  it("is null when there is no range", () => {
    assert.equal(khenEtfiStudyYearOfSingleYearRange(null, null), null);
  });
});
