import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { describe, it } from "node:test";
import { recordCurrentPayloadAndGetUpdatedAt } from "../../../src/khen_etfi/data/khen_etfi_sync_state";
import { instant } from "../../support/instant";
import { seedKhenEtfiSyncState, khenEtfiSyncStateOf } from "../../support/khen_etfi_seeds";

const firstPayload = { name: "مينا", phones: { self: ["+201000000001"] } };
const changedPayload = { name: "مينا عادل", phones: { self: ["+201000000001"] } };

function newRef(): string {
  return randomUUID();
}

describe("recordCurrentPayloadAndGetUpdatedAt", () => {
  it("records a payload never sent at the event time", async () => {
    const ref = newRef();
    const eventTime = instant("2026-11-21T09:00:00.123Z");

    const recorded = await recordCurrentPayloadAndGetUpdatedAt({
      kind: "person",
      ref,
      eventTime,
      currentPayload: async () => firstPayload,
    });

    assert.equal(recorded?.updatedAt.toMillis(), eventTime.toMillis());
    assert.deepEqual(await khenEtfiSyncStateOf("person", ref), {
      payload: firstPayload,
      updatedAt: "2026-11-21T09:00:00.123Z",
    });
  });

  it("keeps the stored updated_at when a later event finds the same payload", async () => {
    const ref = newRef();
    await seedKhenEtfiSyncState("person", ref, firstPayload, "2026-11-21T09:00:00.123Z");

    const recorded = await recordCurrentPayloadAndGetUpdatedAt({
      kind: "person",
      ref,
      eventTime: instant("2026-11-25T09:00:00Z"),
      currentPayload: async () => ({ ...firstPayload }),
    });

    assert.equal(recorded?.updatedAt.toUTC().toISO(), "2026-11-21T09:00:00.123Z");
    assert.equal(
      (await khenEtfiSyncStateOf("person", ref))?.updatedAt,
      "2026-11-21T09:00:00.123Z",
    );
  });

  it("moves updated_at past the stored one when an older event finds a changed payload", async () => {
    const ref = newRef();
    await seedKhenEtfiSyncState("person", ref, firstPayload, "2026-11-21T09:00:00.123Z");

    const recorded = await recordCurrentPayloadAndGetUpdatedAt({
      kind: "person",
      ref,
      eventTime: instant("2026-11-20T09:00:00Z"),
      currentPayload: async () => changedPayload,
    });

    assert.equal(recorded?.updatedAt.toUTC().toISO(), "2026-11-21T09:00:00.124Z");
    assert.deepEqual(await khenEtfiSyncStateOf("person", ref), {
      payload: changedPayload,
      updatedAt: "2026-11-21T09:00:00.124Z",
    });
  });

  it("moves past a stored updated_at that has microseconds", async () => {
    const ref = newRef();
    await seedKhenEtfiSyncState("cohort", ref, firstPayload, "2026-11-21T09:00:00.123456Z");

    const recorded = await recordCurrentPayloadAndGetUpdatedAt({
      kind: "cohort",
      ref,
      eventTime: instant("2026-11-20T09:00:00Z"),
      currentPayload: async () => changedPayload,
    });

    assert.equal(recorded?.updatedAt.toUTC().toISO(), "2026-11-21T09:00:00.124Z");
  });

  it("keeps the newer payload another event recorded while this one was being built", async () => {
    const ref = newRef();
    let currentState = firstPayload;

    const recorded = await recordCurrentPayloadAndGetUpdatedAt({
      kind: "person",
      ref,
      eventTime: instant("2026-11-21T09:00:00Z"),
      currentPayload: async () => {
        const stateSeenByThisEvent = currentState;

        if (stateSeenByThisEvent === firstPayload) {
          currentState = changedPayload;
          await recordCurrentPayloadAndGetUpdatedAt({
            kind: "person",
            ref,
            eventTime: instant("2026-11-21T09:00:05Z"),
            currentPayload: async () => changedPayload,
          });
        }

        return stateSeenByThisEvent;
      },
    });

    assert.deepEqual(await khenEtfiSyncStateOf("person", ref), {
      payload: changedPayload,
      updatedAt: "2026-11-21T09:00:05.000Z",
    });
    assert.deepEqual(recorded?.payload, changedPayload);
  });

  it("records the source as it stands when it changed back while this event was writing", async () => {
    const ref = newRef();
    await seedKhenEtfiSyncState("person", ref, firstPayload, "2026-11-21T09:00:00.000Z");
    let currentState = changedPayload;
    let thisEventHasLoadedTheSource = false;

    const recorded = await recordCurrentPayloadAndGetUpdatedAt({
      kind: "person",
      ref,
      eventTime: instant("2026-11-21T09:00:05Z"),
      currentPayload: async () => {
        const stateSeenByThisEvent = currentState;

        if (!thisEventHasLoadedTheSource) {
          thisEventHasLoadedTheSource = true;
          currentState = firstPayload;
          await recordCurrentPayloadAndGetUpdatedAt({
            kind: "person",
            ref,
            eventTime: instant("2026-11-21T09:00:06Z"),
            currentPayload: async () => firstPayload,
          });
        }

        return stateSeenByThisEvent;
      },
    });

    assert.deepEqual(recorded?.payload, firstPayload);
    assert.deepEqual((await khenEtfiSyncStateOf("person", ref))?.payload, firstPayload);
    assert.ok(recorded!.updatedAt.toMillis() > instant("2026-11-21T09:00:05Z").toMillis());
  });

  it("builds the current payload from the payload sent before", async () => {
    const ref = newRef();
    await seedKhenEtfiSyncState("user", ref, { person_ref: "p1", state: "approved" }, "2026-11-21T09:00:00.123Z");

    const recorded = await recordCurrentPayloadAndGetUpdatedAt({
      kind: "user",
      ref,
      eventTime: instant("2026-11-22T09:00:00Z"),
      currentPayload: async (sentBefore) => ({
        ...(sentBefore as object),
        state: "disabled",
      }),
    });

    assert.deepEqual(recorded?.payload, { person_ref: "p1", state: "disabled" });
  });

  it("builds the current payload without a previous one for a ref never sent", async () => {
    let sentBeforeSeen: unknown = "not called";

    await recordCurrentPayloadAndGetUpdatedAt({
      kind: "user",
      ref: newRef(),
      eventTime: instant("2026-11-22T09:00:00Z"),
      currentPayload: async (sentBefore) => {
        sentBeforeSeen = sentBefore;

        return null;
      },
    });

    assert.equal(sentBeforeSeen, null);
  });

  it("records nothing when there is nothing to send", async () => {
    const ref = newRef();

    const recorded = await recordCurrentPayloadAndGetUpdatedAt({
      kind: "person",
      ref,
      eventTime: instant("2026-11-21T09:00:00Z"),
      currentPayload: async () => null,
    });

    assert.equal(recorded, null);
    assert.equal(await khenEtfiSyncStateOf("person", ref), undefined);
  });
});
