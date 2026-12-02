import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { updatedAtToRecord } from "../../../src/khen_etfi/domain/khen_etfi_updated_at";
import { instant } from "../../support/instant";

const payload = { name: "مينا", phones: { self: ["+201000000001"] } };

describe("updatedAtToRecord", () => {
  const eventTime = instant("2026-11-21T09:00:00.123Z");

  it("is the event time for a record never sent", () => {
    assert.deepEqual(updatedAtToRecord(null, payload, eventTime), {
      changed: true,
      updatedAt: eventTime,
    });
  });

  it("keeps the stored time when the payload is the same, whatever the key order", () => {
    const storedAt = instant("2026-11-20T09:00:00.000Z");

    assert.deepEqual(
      updatedAtToRecord(
        { payload: { phones: { self: ["+201000000001"] }, name: "مينا" }, updatedAt: storedAt },
        payload,
        eventTime,
      ),
      { changed: false, updatedAt: storedAt },
    );
  });

  it("is the event time for a changed payload stored before the event", () => {
    assert.deepEqual(
      updatedAtToRecord(
        { payload: { name: "مينا القديم" }, updatedAt: instant("2026-11-20T09:00:00Z") },
        payload,
        eventTime,
      ),
      { changed: true, updatedAt: eventTime },
    );
  });

  it("is one millisecond after the stored time for a changed payload from an older event", () => {
    const storedAt = instant("2026-11-22T09:00:00.500Z");

    assert.equal(
      updatedAtToRecord(
        { payload: { name: "مينا القديم" }, updatedAt: storedAt },
        payload,
        eventTime,
      ).updatedAt.toMillis(),
      storedAt.toMillis() + 1,
    );
  });

  it("is one millisecond after the stored time for a changed payload from an event at the same time", () => {
    assert.equal(
      updatedAtToRecord(
        { payload: { name: "مينا القديم" }, updatedAt: eventTime },
        payload,
        eventTime,
      ).updatedAt.toMillis(),
      eventTime.toMillis() + 1,
    );
  });
});
