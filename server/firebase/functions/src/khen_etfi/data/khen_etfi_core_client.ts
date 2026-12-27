import { z } from "zod";
import { KhenEtfiSyncKind } from "../domain/khen_etfi_record";
import { assertValidKhenEtfiRef } from "../domain/khen_etfi_ref";
import { KhenEtfiSacramentDate } from "../domain/khen_etfi_sacrament";
import { khenEtfiCoreUrl, khenEtfiIntegrationKey } from "../../platform/secrets";
import { KhenEtfiCallPacer } from "./khen_etfi_call_pacer";

const DEFAULT_TIMEOUT_MS = 10_000;
const TOO_MANY_REQUESTS = 429;
const FIRST_SERVER_ERROR = 500;
const ACCEPTED_TO_WAIT = 202;
const RUN_CONFLICT = 409;
const MS_PER_SECOND = 1000;

export type KhenEtfiCoreCollection =
  | "people"
  | "cohorts"
  | "users"
  | "assignments";

export const KHEN_ETFI_CORE_COLLECTION_OF_KIND: Record<KhenEtfiSyncKind, KhenEtfiCoreCollection> = {
  person: "people",
  cohort: "cohorts",
  user: "users",
  assignment: "assignments",
};

export type KhenEtfiPutOutcome = "applied" | "not_applied" | "waiting" | "refused";

export interface KhenEtfiCoreConfig {
  baseUrl: string;
  integrationKey: string;
  timeoutMs?: number;
  pacer?: KhenEtfiCallPacer;
}

export interface KhenEtfiReconcilePage {
  runId: string;
  kind: KhenEtfiSyncKind;
  items: { ref: string; updatedAt: string }[];
  lastPage: boolean;
  afterResend: boolean;
}

const reconcileAnswer = z.object({
  missing: z.array(z.string()).default([]),
  stale: z.array(z.string()).default([]),
  extra: z.array(z.string()).nullable().default(null),
  done: z.boolean().default(false),
});

export type KhenEtfiReconcileAnswer = z.infer<typeof reconcileAnswer>;

const coreCounts = z.object({
  people: z.number(),
  users: z.number(),
  cohorts: z.number(),
  assignments: z.number(),
});

export type KhenEtfiCoreCounts = z.infer<typeof coreCounts>;

export class KhenEtfiReconcileRunConflict extends Error {
  constructor(kind: KhenEtfiSyncKind) {
    super(`The Khen Etfi Core refused the reconcile run of ${kind} as finished or of another kind`);
  }
}

interface CoreRequest {
  method: "PUT" | "POST" | "GET";
  integrationPath: string;
  description: string;
  body?: object;
}

export class KhenEtfiCoreClient {
  constructor(private readonly config: KhenEtfiCoreConfig) {}

  static fromSecrets(
    { pacer }: { pacer?: KhenEtfiCallPacer } = {},
  ): KhenEtfiCoreClient {
    return new KhenEtfiCoreClient({
      baseUrl: khenEtfiCoreUrl.value(),
      integrationKey: khenEtfiIntegrationKey.value(),
      pacer,
    });
  }

  async putRecord(
    collection: KhenEtfiCoreCollection,
    ref: string,
    record: object,
  ): Promise<KhenEtfiPutOutcome> {
    const response = await this.send({
      method: "PUT",
      integrationPath: `${collection}/${assertValidKhenEtfiRef(ref)}`,
      description: `PUT ${collection} ${ref}`,
      body: record,
    });

    return this.putOutcomeOf(
      response,
      { collection, ref },
      (answer) => answer?.applied === true,
    );
  }

  async putSacraments(
    personRef: string,
    sacraments: KhenEtfiSacramentDate[],
  ): Promise<KhenEtfiPutOutcome> {
    const collection = "people/sacraments";
    const response = await this.send({
      method: "PUT",
      integrationPath: `people/${assertValidKhenEtfiRef(personRef)}/sacraments`,
      description: `PUT ${collection} ${personRef}`,
      body: { sacraments },
    });

    return this.putOutcomeOf(
      response,
      { collection, ref: personRef },
      (answer) => Number(answer?.added ?? 0) > 0,
    );
  }

  async reconcile(page: KhenEtfiReconcilePage): Promise<KhenEtfiReconcileAnswer> {
    const response = await this.send({
      method: "POST",
      integrationPath: "reconcile",
      description: `reconcile ${page.kind}`,
      body: {
        run_id: page.runId,
        kind: page.kind,
        items: page.items.map(({ ref, updatedAt }) => ({ ref, updated_at: updatedAt })),
        last_page: page.lastPage,
        ...(page.afterResend ? { after_resend: true } : {}),
      },
    });

    if (response.status === RUN_CONFLICT) throw new KhenEtfiReconcileRunConflict(page.kind);

    if (!response.ok) {
      throw new Error(`The Khen Etfi Core answered ${response.status} to reconcile ${page.kind}`);
    }

    return reconcileAnswer.parse(await response.json());
  }

  async counts(): Promise<KhenEtfiCoreCounts> {
    const response = await this.send({
      method: "GET",
      integrationPath: "counts",
      description: "GET counts",
    });

    if (!response.ok) {
      throw new Error(`The Khen Etfi Core answered ${response.status} to GET counts`);
    }

    return coreCounts.parse(await response.json());
  }

  private async send(request: CoreRequest): Promise<Response> {
    const pacer = this.config.pacer;
    const maxAttempts = pacer?.maxAttempts ?? 1;

    for (let attempt = 1; ; attempt++) {
      await pacer?.waitForTurn();
      const isLastAttempt = attempt >= maxAttempts;
      let response: Response;

      try {
        response = await this.sendOnce(request);
      } catch (e) {
        if (isLastAttempt) {
          throw new Error(
            `The Khen Etfi Core did not answer ${request.description}: ${String(e)}`,
          );
        }

        await pacer?.backOff({ attempt, retryAfterMs: null });
        continue;
      }

      if (!isRetryableStatus(response.status) || isLastAttempt) return response;

      await response.arrayBuffer().catch(() => null);
      await pacer?.backOff({ attempt, retryAfterMs: retryAfterMsOf(response) });
    }
  }

  private sendOnce({ method, integrationPath, body }: CoreRequest): Promise<Response> {
    return fetch(
      `${this.config.baseUrl.replace(/\/+$/, "")}/v1/integration/${integrationPath}`,
      {
        method,
        headers: {
          "X-Integration-Key": this.config.integrationKey,
          "Content-Type": "application/json",
        },
        body: body === undefined ? undefined : JSON.stringify(body),
        signal: AbortSignal.timeout(this.config.timeoutMs ?? DEFAULT_TIMEOUT_MS),
      },
    );
  }

  private async putOutcomeOf(
    response: Response,
    { collection, ref }: { collection: string; ref: string },
    isApplied: (answer: Record<string, unknown> | null) => boolean,
  ): Promise<KhenEtfiPutOutcome> {
    const answer = await response.json().catch(() => null);

    if (response.status === ACCEPTED_TO_WAIT) return "waiting";
    if (response.ok) return isApplied(answer) ? "applied" : "not_applied";

    if (isRetryableStatus(response.status)) {
      throw new Error(
        `The Khen Etfi Core answered ${response.status} to PUT ${collection} ${ref}`,
      );
    }

    console.error("The Khen Etfi Core refused a record, not retrying", {
      status: response.status,
      collection,
      ref,
      details: answer?.error?.details ?? null,
    });

    return "refused";
  }
}

function isRetryableStatus(status: number): boolean {
  return status === TOO_MANY_REQUESTS || status >= FIRST_SERVER_ERROR;
}

function retryAfterMsOf(response: Response): number | null {
  const seconds = Number(response.headers.get("retry-after") ?? "");

  return Number.isFinite(seconds) && seconds > 0 ? seconds * MS_PER_SECOND : null;
}
