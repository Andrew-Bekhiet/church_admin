import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { AttendanceExportRequestSchema } from "../../src/attendance_export/domain/attendance_export_request";

function isAccepted(dayFrom: string, dayTo: string): boolean {
  return AttendanceExportRequestSchema.safeParse({
    meetingId: "0198f3a2-7c1e-7abc-9b04-0123456789ab",
    audience: "onlyPersons",
    dayFrom,
    dayTo,
  }).success;
}

describe("the period of an attendance export", () => {
  it("may be a single day", () => {
    assert.equal(isAccepted("2026-10-02", "2026-10-02"), true);
  });

  it("may be a whole leap year but not a day more", () => {
    assert.equal(isAccepted("2028-01-01", "2028-12-31"), true);
    assert.equal(isAccepted("2028-01-01", "2029-01-01"), false);
  });

  it("may not end before it starts", () => {
    assert.equal(isAccepted("2026-10-02", "2026-10-01"), false);
  });

  it("may not hold a date that does not exist, or that the database cannot store", () => {
    assert.equal(isAccepted("2026-02-30", "2026-03-01"), false);
    assert.equal(isAccepted("0000-01-01", "0000-01-02"), false);
  });
});
