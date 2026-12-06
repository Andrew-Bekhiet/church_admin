import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  ServantAssignmentRecord,
  currentServantAssignmentPayload,
} from "../../../src/khen_etfi/domain/khen_etfi_servant_assignment";

const PERSON_ID = "6f1c2a4e-0b7d-4c1e-9a55-3d2f7e8b9c01";
const SERVICE_ID = "0d9f4b7e-1c2a-4e5f-8a6b-7c8d9e0f1a2b";
const GROUP_ID = "9e8d7c6b-5a4f-4e3d-8c2b-1a0f9e8d7c6b";

function serviceAssignment(
  overrides: Partial<ServantAssignmentRecord> = {},
): ServantAssignmentRecord {
  return {
    servant: { userType: "human", personId: PERSON_ID, approved: true },
    cohort: { kind: "service", id: SERVICE_ID },
    serviceGender: null,
    serviceStudyYear: null,
    allowEdit: false,
    adminOnUsers: false,
    ...overrides,
  };
}

describe("currentServantAssignmentPayload", () => {
  it("lets a servant view a service for every gender and year when the row limits neither", () => {
    assert.deepEqual(currentServantAssignmentPayload(serviceAssignment(), null), {
      kind: "servant",
      person_ref: PERSON_ID,
      cohort_ref: `svc:${SERVICE_ID}`,
      scope: { gender: null, study_year: null },
      permissions: ["view"],
    });
  });

  it("limits a service servant to the row's gender and study year", () => {
    const payload = currentServantAssignmentPayload(
      serviceAssignment({ serviceGender: false, serviceStudyYear: 5 }),
      null,
    );

    assert.deepEqual(payload?.scope, { gender: "female", study_year: 5 });
  });

  it("sends nothing for a servant limited to a baby class, KG, year zero or a year past the Core's last", () => {
    assert.deepEqual(
      [-4, -1, 0, 19].map((serviceStudyYear) =>
        currentServantAssignmentPayload(serviceAssignment({ serviceStudyYear }), null)),
      [null, null, null, null],
    );
  });

  it("deletes a servant sent before once he is limited to a year the Core cannot hold", () => {
    const sentBefore = currentServantAssignmentPayload(
      serviceAssignment({ serviceStudyYear: 5 }),
      null,
    );

    assert.deepEqual(
      currentServantAssignmentPayload(serviceAssignment({ serviceStudyYear: 19 }), sentBefore),
      { ...sentBefore, deleted: true },
    );
  });

  it("adds set_rule for a servant who may edit, and follow_servants for one who manages users", () => {
    assert.deepEqual(
      [
        currentServantAssignmentPayload(serviceAssignment({ allowEdit: true }), null)?.permissions,
        currentServantAssignmentPayload(
          serviceAssignment({ allowEdit: true, adminOnUsers: true }),
          null,
        )?.permissions,
      ],
      [["view", "set_rule"], ["view", "set_rule", "follow_servants"]],
    );
  });

  it("never limits a group servant by gender or year", () => {
    const payload = currentServantAssignmentPayload(
      serviceAssignment({
        cohort: { kind: "group", id: GROUP_ID },
        serviceGender: true,
        serviceStudyYear: 4,
      }),
      null,
    );

    assert.equal(payload?.cohort_ref, `grp:${GROUP_ID}`);
    assert.deepEqual(payload?.scope, { gender: null, study_year: null });
  });

  const skipCases: [string, ServantAssignmentRecord | null][] = [
    ["a deleted row", null],
    ["an area row", serviceAssignment({ cohort: null })],
    [
      "a servant without a linked person",
      serviceAssignment({ servant: { userType: "human", personId: null, approved: true } }),
    ],
    [
      "a servant not approved",
      serviceAssignment({ servant: { userType: "human", personId: PERSON_ID, approved: false } }),
    ],
    [
      "an automated account",
      serviceAssignment({ servant: { userType: "maintenance_bot", personId: PERSON_ID, approved: true } }),
    ],
  ];

  for (const [skipCase, assignment] of skipCases) {
    it(`sends nothing for ${skipCase} never sent before`, () => {
      assert.equal(currentServantAssignmentPayload(assignment, null), null);
    });

    it(`deletes ${skipCase} sent before, keeping what was sent`, () => {
      const sentBefore = currentServantAssignmentPayload(serviceAssignment(), null);

      assert.deepEqual(currentServantAssignmentPayload(assignment, sentBefore), {
        ...sentBefore,
        deleted: true,
      });
    });
  }
});
