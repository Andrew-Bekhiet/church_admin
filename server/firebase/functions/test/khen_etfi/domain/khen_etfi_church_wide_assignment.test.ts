import { DateTime } from "luxon";
import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  ChurchWideGrantHolder,
  churchWideAssignmentsOf,
  currentChurchWideAssignmentPayload,
  sentChurchWideAssignmentRefsToRecheck,
} from "../../../src/khen_etfi/domain/khen_etfi_church_wide_assignment";

const UID = "3b2a1c0d-9e8f-4a7b-8c6d-5e4f3a2b1c0d";
const PERSON_ID = "6f1c2a4e-0b7d-4c1e-9a55-3d2f7e8b9c01";
const SERVICE_ID = "0d9f4b7e-1c2a-4e5f-8a6b-7c8d9e0f1a2b";
const GROUP_ID = "9e8d7c6b-5a4f-4e3d-8c2b-1a0f9e8d7c6b";
const COHORTS = [
  { kind: "service" as const, id: SERVICE_ID },
  { kind: "group" as const, id: GROUP_ID },
];

function holderOf(
  grants: string[],
  overrides: Partial<ChurchWideGrantHolder> = {},
): ChurchWideGrantHolder {
  return { uid: UID, userType: "human", personId: PERSON_ID, approved: true, grants, ...overrides };
}

function servantOnEveryCohortWith(permissions: string[]) {
  return [
    {
      ref: `cw:${UID}:svc:${SERVICE_ID}`,
      payload: {
        kind: "servant",
        person_ref: PERSON_ID,
        cohort_ref: `svc:${SERVICE_ID}`,
        scope: { gender: null, study_year: null },
        permissions,
      },
    },
    {
      ref: `cw:${UID}:grp:${GROUP_ID}`,
      payload: {
        kind: "servant",
        person_ref: PERSON_ID,
        cohort_ref: `grp:${GROUP_ID}`,
        scope: { gender: null, study_year: null },
        permissions,
      },
    },
  ];
}

describe("churchWideAssignmentsOf", () => {
  it("makes a holder of all three church-wide grants the priest", () => {
    assert.deepEqual(
      churchWideAssignmentsOf(holderOf(["readAllData", "writeAllData", "manageAllUsers"]), COHORTS),
      [{ ref: `p:${UID}`, payload: { kind: "priest", person_ref: PERSON_ID } }],
    );
  });

  const grantsTakingEffectAsInChurchAdmin: [string[], string[]][] = [
    [["readAllData"], ["view"]],
    [["readAllData", "writeAllData"], ["view", "set_rule"]],
    [["readAllData", "manageAllUsers"], ["view"]],
  ];

  for (const [grants, permissions] of grantsTakingEffectAsInChurchAdmin) {
    it(`lets a holder of ${grants.join(" and ")} ${permissions.join(" and ")} on every service and group`, () => {
      assert.deepEqual(
        churchWideAssignmentsOf(holderOf(grants), COHORTS),
        servantOnEveryCohortWith(permissions),
      );
    });
  }

  const holdersChurchAdminGivesNothingChurchWide: [string, ChurchWideGrantHolder][] = [
    ["no church-wide grant", holderOf([])],
    ["writeAllData without readAllData", holderOf(["writeAllData"])],
    ["manageAllUsers without readAllData", holderOf(["manageAllUsers"])],
    ["writeAllData and manageAllUsers without readAllData", holderOf(["writeAllData", "manageAllUsers"])],
    ["a user not approved", holderOf(["readAllData"], { approved: false })],
    ["an automated account", holderOf(["readAllData"], { userType: "maintenance_bot" })],
    ["a user without a linked person", holderOf(["readAllData"], { personId: null })],
  ];

  for (const [holderCase, holder] of holdersChurchAdminGivesNothingChurchWide) {
    it(`gives nothing to ${holderCase}`, () => {
      assert.deepEqual(churchWideAssignmentsOf(holder, COHORTS), []);
    });
  }
});

describe("currentChurchWideAssignmentPayload", () => {
  it("sends the assignment the user's grants give", () => {
    const priest = { kind: "priest" as const, person_ref: PERSON_ID };

    assert.deepEqual(currentChurchWideAssignmentPayload(priest, null), priest);
  });

  it("deletes an assignment sent before that the user's grants no longer give, keeping what was sent", () => {
    const [{ payload: sentBefore }] = servantOnEveryCohortWith(["view"]);

    assert.deepEqual(currentChurchWideAssignmentPayload(null, sentBefore), {
      ...sentBefore,
      deleted: true,
    });
  });

  it("deletes the priest sent before once the user is no longer the priest", () => {
    const sentBefore = { kind: "priest", person_ref: PERSON_ID };

    assert.deepEqual(currentChurchWideAssignmentPayload(null, sentBefore), {
      ...sentBefore,
      deleted: true,
    });
  });

  it("sends nothing for an assignment neither given nor sent before", () => {
    assert.equal(currentChurchWideAssignmentPayload(null, null), null);
  });
});

describe("sentChurchWideAssignmentRefsToRecheck", () => {
  it("rechecks live assignments and deletions this event may have recorded, not older deletions", () => {
    const eventTime = DateTime.fromISO("2026-11-22T10:30:00.654Z");

    assert.deepEqual(
      sentChurchWideAssignmentRefsToRecheck(
        [
          { ref: "live", deleted: false, updatedAt: eventTime.minus({ days: 1 }) },
          { ref: "deleted by this event", deleted: true, updatedAt: eventTime },
          { ref: "deleted after this event", deleted: true, updatedAt: eventTime.plus({ seconds: 1 }) },
          { ref: "deleted before this event", deleted: true, updatedAt: eventTime.minus({ seconds: 1 }) },
        ],
        eventTime,
      ),
      ["live", "deleted by this event", "deleted after this event"],
    );
  });
});
