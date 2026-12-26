import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { assertNoMixedServiceScopes } from "../../src/auth/assert_no_mixed_service_scopes";

const SUNDAY_SCHOOL = "00000000-0000-0000-0000-0000000000b1";
const YOUTH = "00000000-0000-0000-0000-0000000000b2";
const AREA = "00000000-0000-0000-0000-0000000000a1";
const MIXED_SCOPES_ERROR = {
  code: "failed-precondition",
  message: "user/mixed-service-scopes",
};

describe("the scopes of a new servant", () => {
  it("are refused when they hold a whole service and one of its study years", () => {
    assert.throws(
      () =>
        assertNoMixedServiceScopes([
          { adminOnService: SUNDAY_SCHOOL, serviceStudyYear: 3 },
          { adminOnService: SUNDAY_SCHOOL },
        ]),
      MIXED_SCOPES_ERROR,
    );
  });

  it("are refused when the two scopes are for different genders", () => {
    assert.throws(
      () =>
        assertNoMixedServiceScopes([
          { adminOnService: SUNDAY_SCHOOL, serviceGender: false },
          {
            adminOnService: SUNDAY_SCHOOL,
            serviceStudyYear: 3,
            serviceGender: true,
          },
        ]),
      MIXED_SCOPES_ERROR,
    );
  });

  it("may hold several study years of a service", () => {
    assertNoMixedServiceScopes([
      { adminOnService: SUNDAY_SCHOOL, serviceStudyYear: 3 },
      { adminOnService: SUNDAY_SCHOOL, serviceStudyYear: 4 },
    ]);
  });

  it("may hold a whole service, a study year of another one, and an area", () => {
    assertNoMixedServiceScopes([
      { adminOnService: SUNDAY_SCHOOL },
      { adminOnService: YOUTH, serviceStudyYear: 3 },
      { adminOnArea: AREA },
    ]);
  });
});
