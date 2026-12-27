import assert from "node:assert/strict";
import { afterAll, afterEach, beforeAll, describe, it, vi } from "vitest";
import { KhenEtfiCallPacer } from "../../../src/khen_etfi/core/khen_etfi_call_pacer";
import { KhenEtfiCoreClient } from "../../../src/khen_etfi/core/khen_etfi_core_client";
import { FakeClock } from "../../support/fake_clock";
import { FakeKhenEtfiCore, startFakeKhenEtfiCore } from "../../support/fake_khen_etfi_core";

const ONE_MINUTE_MS = 60_000;

function mostCallsStartedInAnyMinute(startTimes: number[]): number {
  const sorted = [...startTimes].sort((a, b) => a - b);
  let most = 0;
  let windowStart = 0;

  sorted.forEach((startTime, index) => {
    while (sorted[windowStart] <= startTime - ONE_MINUTE_MS) windowStart++;
    most = Math.max(most, index - windowStart + 1);
  });

  return most;
}

describe("KhenEtfiCallPacer", () => {
  it("starts at most 1000 calls in any minute, even when callers wait together", async () => {
    const clock = new FakeClock();
    const pacer = new KhenEtfiCallPacer({ clock });
    const startTimes: number[] = [];

    await clock.runUntilSettled(Promise.all(
      Array.from({ length: 2500 }, async () => {
        await pacer.waitForTurn();
        startTimes.push(clock.now());
      }),
    ));

    assert.equal(startTimes.length, 2500);
    assert.ok(mostCallsStartedInAnyMinute(startTimes) <= 1000);
  });

  it("does not hold back calls that are already spaced out", async () => {
    const clock = new FakeClock();
    const pacer = new KhenEtfiCallPacer({ clock });

    await clock.runUntilSettled((async () => {
      await pacer.waitForTurn();
      await clock.sleep(5_000);
      await pacer.waitForTurn();
    })());

    assert.equal(clock.now(), 5_000);
  });
});

describe("KhenEtfiCoreClient with a pacer", () => {
  let core: FakeKhenEtfiCore;
  let clock: FakeClock;
  let client: KhenEtfiCoreClient;

  beforeAll(async () => {
    core = await startFakeKhenEtfiCore();
  });

  afterAll(() => core.close());

  afterEach(() => {
    core.received.length = 0;
    vi.restoreAllMocks();
  });

  function newPacedClient(): KhenEtfiCoreClient {
    clock = new FakeClock();

    return new KhenEtfiCoreClient({
      baseUrl: core.baseUrl,
      integrationKey: "the-integration-key",
      timeoutMs: 200,
      pacer: new KhenEtfiCallPacer({ clock, maxAttempts: 3 }),
    });
  }

  it("waits as long as the Core's Retry-After asks after a 429, then sends again", async () => {
    client = newPacedClient();
    core.answerNextRequestsWith(
      { status: 429, headers: { "retry-after": "20" } },
      { status: 200, body: { applied: true } },
    );

    const outcome = await clock.runUntilSettled(client.putRecord("cohorts", "svc:paced-1", {
      name: "service",
      updated_at: "2026-11-21T09:00:00.000Z",
    }));

    assert.equal(outcome, "applied");
    assert.deepEqual(core.putPaths(), [
      "/v1/integration/cohorts/svc:paced-1",
      "/v1/integration/cohorts/svc:paced-1",
    ]);
    assert.ok(clock.now() >= 20_000);
  });

  it("sends again after a 5xx or a timeout, each with its own full timeout", async () => {
    client = newPacedClient();
    core.answerNextRequestsWith(
      { status: 503 },
      { status: 200, body: { applied: true }, delayMs: 1000 },
      { status: 200, body: { applied: true } },
    );

    const outcome = await clock.runUntilSettled(client.putRecord("cohorts", "svc:paced-2", {
      name: "service",
      updated_at: "2026-11-21T09:00:00.000Z",
    }));

    assert.equal(outcome, "applied");
    assert.equal(core.putPaths().length, 3);
  });

  it("holds back another caller's call while one waits out a 429", async () => {
    client = newPacedClient();
    core.answerNextRequestsWith(
      { status: 429, headers: { "retry-after": "30" } },
      { status: 200, body: { applied: true } },
      { status: 200, body: { applied: true } },
    );
    const record = { name: "service", updated_at: "2026-11-21T09:00:00.000Z" };
    const sendTimesByUrl = new Map<string, number[]>();
    const realFetch = globalThis.fetch;
    vi.spyOn(globalThis, "fetch").mockImplementation((input, init) => {
      const url = String(input);
      sendTimesByUrl.set(url, [...(sendTimesByUrl.get(url) ?? []), clock.now()]);

      return realFetch(input, init);
    });

    const throttledCall = client.putRecord("cohorts", "svc:paced-4", record);
    await clock.untilSomeoneSleeps();
    const otherCall = client.putRecord("cohorts", "svc:paced-5", record);
    await clock.runUntilSettled(Promise.all([throttledCall, otherCall]));

    const [otherCallSentAt] = sendTimesByUrl.get(`${core.baseUrl}/v1/integration/cohorts/svc:paced-5`) ?? [];
    assert.ok(otherCallSentAt >= 30_000, `sent at ${otherCallSentAt}`);
  });

  it("gives up and throws once every attempt failed", async () => {
    client = newPacedClient();
    core.answerNextRequestsWith({ status: 500 }, { status: 500 }, { status: 500 });

    await assert.rejects(clock.runUntilSettled(client.putRecord("cohorts", "svc:paced-3", {
      name: "service",
      updated_at: "2026-11-21T09:00:00.000Z",
    })));
    assert.equal(core.putPaths().length, 3);
  });
});
