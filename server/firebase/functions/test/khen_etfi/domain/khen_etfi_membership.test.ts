import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  idsWhoseClassMembershipToResend,
  currentMembershipPayload,
} from "../../../src/khen_etfi/domain/khen_etfi_membership";
import { instant } from "../../support/instant";

const PERSON_ID = "6f1c2a4e-0b7d-4c1e-9a55-3d2f7e8b9c01";
const SERVICE_ID = "0d9f4b7e-1c2a-4e5f-8a6b-7c8d9e0f1a2b";

describe("currentMembershipPayload", () => {
  const membership = { personId: PERSON_ID, cohort: { kind: "service", id: SERVICE_ID } } as const;

  it("sends a current membership without deleted", () => {
    assert.deepEqual(currentMembershipPayload({ ...membership, isMember: true }, null), {
      kind: "membership",
      person_ref: PERSON_ID,
      cohort_ref: `svc:${SERVICE_ID}`,
    });
  });

  it("sends nothing for a membership that never existed", () => {
    assert.equal(currentMembershipPayload({ ...membership, isMember: false }, null), null);
  });

  it("deletes a membership that was sent before", () => {
    const sentBefore = { kind: "membership", person_ref: PERSON_ID, cohort_ref: `svc:${SERVICE_ID}` };

    assert.deepEqual(currentMembershipPayload({ ...membership, isMember: false }, sentBefore), {
      ...sentBefore,
      deleted: true,
    });
  });
});

describe("idsWhoseClassMembershipToResend", () => {
  const eventTime = instant("2026-11-22T10:30:00.654Z");

  it("resends current memberships and the ones sent before that are no longer current", () => {
    assert.deepEqual(
      idsWhoseClassMembershipToResend({
        currentIds: ["c1", "c2"],
        sentBefore: [
          { id: "c2", deleted: false, updatedAt: instant("2026-11-21T09:00:00Z") },
          { id: "c3", deleted: false, updatedAt: instant("2026-11-21T09:00:00Z") },
        ],
        eventTime,
      }),
      ["c1", "c2", "c3"],
    );
  });

  it("resends a deletion this event already recorded, so a retry after a failed send repeats it", () => {
    assert.deepEqual(
      idsWhoseClassMembershipToResend({
        currentIds: [],
        sentBefore: [
          { id: "deleted-by-this-event", deleted: true, updatedAt: eventTime },
          { id: "deleted-long-ago", deleted: true, updatedAt: instant("2026-11-21T09:00:00Z") },
        ],
        eventTime,
      }),
      ["deleted-by-this-event"],
    );
  });
});
