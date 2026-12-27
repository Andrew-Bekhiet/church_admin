import assert from "node:assert/strict";
import { afterAll, afterEach, beforeAll, describe, it, vi } from "vitest";
import {
  KhenEtfiCoreClient,
  KhenEtfiReconcileRunConflict,
} from "../../../src/khen_etfi/core/khen_etfi_core_client";
import { FakeKhenEtfiCore, coreErrorOf, startFakeKhenEtfiCore } from "../../support/fake_khen_etfi_core";

const INTEGRATION_KEY = "the-integration-key";
const RUN_ID = "0193b1c2-0000-7000-8000-000000000001";

describe("KhenEtfiCoreClient answers", () => {
  let core: FakeKhenEtfiCore;
  let client: KhenEtfiCoreClient;

  beforeAll(async () => {
    core = await startFakeKhenEtfiCore();
    client = new KhenEtfiCoreClient({ baseUrl: core.baseUrl, integrationKey: INTEGRATION_KEY });
  });

  afterAll(() => core.close());

  afterEach(() => {
    core.received.length = 0;
    vi.restoreAllMocks();
  });

  it("says whether the Core applied a record, kept it waiting, or refused it", async () => {
    vi.spyOn(console, "error").mockImplementation(() => undefined);
    const record = { name: "service", updated_at: "2026-11-21T09:00:00.000Z" };

    core.answerNextRequestsWith(
      { status: 200, body: { ref: "svc:answers-1", applied: true, state: "active" } },
      { status: 200, body: { ref: "svc:answers-1", applied: false, state: null } },
      { status: 202, body: { applied: false, state: "waiting_for_person" } },
      {
        status: 422,
        body: coreErrorOf("validation_failed", "A field is invalid", {
          fields: [{ field: "kind", problems: ["Required"] }],
        }),
      },
    );

    const first = await client.putRecord("cohorts", "svc:answers-1", record);
    const repeated = await client.putRecord("cohorts", "svc:answers-1", record);
    const waiting = await client.putRecord("users", "auth-answers-1", record);
    const refused = await client.putRecord("cohorts", "svc:answers-2", record);

    assert.deepEqual([first, repeated, waiting, refused], [
      "applied",
      "not_applied",
      "waiting",
      "refused",
    ]);
  });

  it("says whether the Core added sacrament dates or kept them waiting", async () => {
    const sacraments = [{ kind: "confession" as const, date: "2026-11-20" }];

    core.answerNextRequestsWith(
      { status: 200, body: { added: 1, waiting: false } },
      { status: 200, body: { added: 0, waiting: false } },
      { status: 202, body: { added: 0, waiting: true } },
    );

    const added = await client.putSacraments("answers-person-1", sacraments);
    const known = await client.putSacraments("answers-person-1", sacraments);
    const waiting = await client.putSacraments("answers-person-2", sacraments);

    assert.deepEqual([added, known, waiting], ["applied", "not_applied", "waiting"]);
  });

  it("posts a reconcile page and reads back what the Core lacks", async () => {
    core.answerNextRequestsWith({
      status: 200,
      body: { missing: ["answers-never-sent"], stale: ["answers-held"], extra: [], done: true },
    });

    const answer = await client.reconcile({
      runId: RUN_ID,
      kind: "person",
      items: [
        { ref: "answers-held", updatedAt: "2026-11-22T09:00:00.000Z" },
        { ref: "answers-never-sent", updatedAt: "2026-11-21T09:00:00.000Z" },
      ],
      lastPage: true,
      afterResend: false,
    });

    assert.deepEqual(core.reconcilePages().map((page) => page.body), [{
      run_id: RUN_ID,
      kind: "person",
      items: [
        { ref: "answers-held", updated_at: "2026-11-22T09:00:00.000Z" },
        { ref: "answers-never-sent", updated_at: "2026-11-21T09:00:00.000Z" },
      ],
      last_page: true,
    }]);
    assert.equal(core.received[0].headers["x-integration-key"], INTEGRATION_KEY);
    assert.deepEqual(answer, {
      missing: ["answers-never-sent"],
      stale: ["answers-held"],
      extra: [],
      done: true,
    });
  });

  it("marks only the run's first page after a resend", async () => {
    core.answerNextRequestsWith({ status: 200, body: { missing: [], stale: [], extra: [], done: true } });

    await client.reconcile({
      runId: "0193b1c2-0000-7000-8000-000000000002",
      kind: "cohort",
      items: [],
      lastPage: true,
      afterResend: true,
    });

    assert.equal(core.reconcilePages()[0].body.after_resend, true);
  });

  it("throws a run conflict when the Core answers 409", async () => {
    core.answerNextRequestsWith({ status: 409, body: coreErrorOf("conflict", "The run is finished or of another kind") });

    await assert.rejects(
      client.reconcile({ runId: RUN_ID, kind: "user", items: [], lastPage: true, afterResend: false }),
      KhenEtfiReconcileRunConflict,
    );
  });

  it("throws when the Core fails a reconcile page", async () => {
    core.answerNextRequestsWith({ status: 503 });

    await assert.rejects(
      client.reconcile({ runId: RUN_ID, kind: "user", items: [], lastPage: true, afterResend: false }),
      (error: unknown) => error instanceof Error && !(error instanceof KhenEtfiReconcileRunConflict),
    );
  });

  it("reads the Core's counts per kind", async () => {
    core.answerNextRequestsWith({
      status: 200,
      body: { people: 46, users: 10, cohorts: 11, assignments: 47 },
    });

    assert.deepEqual(await client.counts(), { people: 46, users: 10, cohorts: 11, assignments: 47 });
    assert.equal(core.received[0].method, "GET");
    assert.equal(core.received[0].path, "/v1/integration/counts");
  });
});
