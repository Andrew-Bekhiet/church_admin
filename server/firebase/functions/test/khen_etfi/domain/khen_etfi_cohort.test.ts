import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  classCohortOf,
  groupCohortOf,
  serviceCohortOf,
} from "../../../src/khen_etfi/domain/khen_etfi_cohort";

const SERVICE_ID = "0b7d6f1c-2a4e-4c1e-9a55-3d2f7e8b9c01";
const CLASS_ID = "4c1e0b7d-6f1c-2a4e-9a55-3d2f7e8b9c02";
const GROUP_ID = "9a554c1e-0b7d-6f1c-2a4e-3d2f7e8b9c03";

describe("serviceCohortOf", () => {
  it("is a top-level service cohort with the year of a single-year service", () => {
    assert.deepEqual(
      serviceCohortOf({
        id: SERVICE_ID,
        name: "ابتدائي",
        studyYearFrom: 4,
        studyYearTo: 4,
        deleted: false,
      }),
      {
        ref: `svc:${SERVICE_ID}`,
        payload: {
          name: "ابتدائي",
          kind: "service",
          parent_ref: null,
          study_year: 4,
        },
      },
    );
  });

  it("has no study year for a service covering several years", () => {
    assert.equal(
      serviceCohortOf({
        id: SERVICE_ID,
        name: "ابتدائي",
        studyYearFrom: 1,
        studyYearTo: 6,
        deleted: false,
      }).payload.study_year,
      null,
    );
  });

  it("marks a deleted service as deleted", () => {
    assert.equal(
      serviceCohortOf({
        id: SERVICE_ID,
        name: "ابتدائي",
        studyYearFrom: null,
        studyYearTo: null,
        deleted: true,
      }).payload.deleted,
      true,
    );
  });

  it("cuts a name longer than 200 characters to 200", () => {
    const longName = "خ".repeat(250);

    assert.equal(
      serviceCohortOf({
        id: SERVICE_ID,
        name: longName,
        studyYearFrom: null,
        studyYearTo: null,
        deleted: false,
      }).payload.name,
      "خ".repeat(200),
    );
  });
});

describe("classCohortOf", () => {
  it("is a class under its service with the year of a single-year class", () => {
    assert.deepEqual(
      classCohortOf({
        id: CLASS_ID,
        name: "فصل رابعة ابتدائي",
        serviceId: SERVICE_ID,
        studyYearFrom: 4,
        studyYearTo: 4,
        deleted: false,
      }),
      {
        ref: `cls:${CLASS_ID}`,
        payload: {
          name: "فصل رابعة ابتدائي",
          kind: "class",
          parent_ref: `svc:${SERVICE_ID}`,
          study_year: 4,
        },
      },
    );
  });

  it("has no study year for a class covering several years", () => {
    assert.equal(
      classCohortOf({
        id: CLASS_ID,
        name: "فصل",
        serviceId: SERVICE_ID,
        studyYearFrom: 4,
        studyYearTo: 5,
        deleted: false,
      }).payload.study_year,
      null,
    );
  });
});

describe("groupCohortOf", () => {
  it("is a top-level group without a study year", () => {
    assert.deepEqual(
      groupCohortOf({ id: GROUP_ID, name: "كورال", deleted: true }),
      {
        ref: `grp:${GROUP_ID}`,
        payload: {
          name: "كورال",
          kind: "group",
          parent_ref: null,
          study_year: null,
          deleted: true,
        },
      },
    );
  });
});
