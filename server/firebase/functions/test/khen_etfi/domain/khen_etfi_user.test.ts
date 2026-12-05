import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  KhenEtfiUserRecord,
  currentKhenEtfiUserPayload,
} from "../../../src/khen_etfi/domain/khen_etfi_user";

const PERSON_ID = "6f1c2a4e-0b7d-4c1e-9a55-3d2f7e8b9c01";

function humanUser(overrides: Partial<KhenEtfiUserRecord> = {}): KhenEtfiUserRecord {
  return { userType: "human", personId: PERSON_ID, approved: true, ...overrides };
}

describe("currentKhenEtfiUserPayload", () => {
  it("sends an approved user as approved with his person", () => {
    assert.deepEqual(currentKhenEtfiUserPayload(humanUser(), null), {
      person_ref: PERSON_ID,
      state: "approved",
    });
  });

  it("sends a user without the approved permission as pending", () => {
    assert.deepEqual(currentKhenEtfiUserPayload(humanUser({ approved: false }), null), {
      person_ref: PERSON_ID,
      state: "pending",
    });
  });

  const skipCases: [string, KhenEtfiUserRecord | null][] = [
    ["a deleted user", null],
    ["an automated account", humanUser({ userType: "fingerprint_bot" })],
    ["a user without a linked person", humanUser({ personId: null })],
  ];

  for (const [skipCase, user] of skipCases) {
    it(`sends nothing for ${skipCase} never sent before`, () => {
      assert.equal(currentKhenEtfiUserPayload(user, null), null);
    });

    it(`disables ${skipCase} sent before, keeping the person sent`, () => {
      assert.deepEqual(
        currentKhenEtfiUserPayload(user, { person_ref: "900", state: "approved" }),
        { person_ref: "900", state: "disabled" },
      );
    });
  }
});
