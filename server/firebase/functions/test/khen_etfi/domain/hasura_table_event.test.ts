import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { hasuraTableEvent } from "../../../src/khen_etfi/domain/hasura_table_event";

const capturedHasuraEvent = {
  created_at: "2026-12-02T13:56:13.953289",
  delivery_info: { current_retry: 0, max_retries: 10 },
  event: {
    data: { new: { id: "p1", name: "مينا" }, old: null },
    op: "INSERT",
    session_variables: null,
    trace_context: null,
  },
  id: "a831efa6-daee-43f6-935d-19e4d439b9d8",
  table: { name: "persons", schema: "public" },
  trigger: { name: "sync_persons_to_khen_etfi" },
};

describe("hasuraTableEvent", () => {
  it("reads Hasura's zone-less created_at as UTC, cut to the millisecond", () => {
    const parsed = hasuraTableEvent.parse(capturedHasuraEvent);

    assert.equal(parsed.eventTime.toUTC().toISO(), "2026-12-02T13:56:13.953Z");
  });

  it("names the source table as schema.table and keeps both rows", () => {
    const parsed = hasuraTableEvent.parse(capturedHasuraEvent);

    assert.deepEqual(
      [parsed.sourceTable, parsed.op, parsed.oldRow, parsed.newRow],
      ["public.persons", "INSERT", null, { id: "p1", name: "مينا" }],
    );
  });

  it("accepts an event redelivered by hand from the console", () => {
    const parsed = hasuraTableEvent.parse({
      ...capturedHasuraEvent,
      event: { ...capturedHasuraEvent.event, op: "MANUAL" },
    });

    assert.equal(parsed.op, "MANUAL");
  });

  it("rejects a body that is not a Hasura event", () => {
    assert.equal(
      hasuraTableEvent.safeParse({ event: { op: "INSERT" } }).success,
      false,
    );
  });
});
