import { randomUUID } from "node:crypto";
import { IncomingHttpHeaders, createServer } from "node:http";
import { AddressInfo } from "node:net";
import { z } from "zod";
import {
  CORE_RECORD_RULES_BY_COLLECTION,
  CoreRecordChange,
  CoreRecordRule,
  coreSacramentDates,
} from "./khen_etfi_core_record_rules";

export interface RequestReceivedByCore {
  method: string;
  path: string;
  headers: IncomingHttpHeaders;
  body: unknown;
  answer: CoreAnswer;
}

export interface CoreAnswer {
  status: number;
  body?: unknown;
  delayMs?: number;
  headers?: Record<string, string>;
}

export interface ReconcilePageReceived {
  body: ReconcilePageBody;
  answer: CoreAnswer;
}

interface ReconcilePageBody {
  run_id: string;
  kind: string;
  items: { ref: string; updated_at: string }[];
  last_page: boolean;
  after_resend?: boolean;
}

export interface FakeKhenEtfiCore {
  baseUrl: string;
  received: RequestReceivedByCore[];
  answerWith(answer: CoreAnswer | null): void;
  answerPathWith(path: string, answer: CoreAnswer | null): void;
  answerNextRequestsWith(...answers: CoreAnswer[]): void;
  answerReconcilePagesOfKindWith(kind: string, answer: CoreAnswer | null): void;
  acceptedBodiesPutTo(path: string): unknown[];
  putPaths(): string[];
  reconcilePages(): ReconcilePageReceived[];
  forgetRecords(collection: string, refs: string[]): void;
  close(): Promise<void>;
}

interface HeldRecord {
  updatedAt: string;
  deleted: boolean;
}

const INTEGRATION_PREFIX = "/v1/integration/";
const UNPROCESSABLE_CONTENT = 422;
const FIRST_CLIENT_ERROR = 400;
const RECONCILE_PATH = `${INTEGRATION_PREFIX}reconcile`;
const RECORD_COLLECTIONS = ["people", "cohorts", "users", "assignments"] as const;
const COLLECTION_OF_RECONCILE_KIND: Record<string, string> = {
  person: "people",
  cohort: "cohorts",
  user: "users",
  assignment: "assignments",
};

class KhenEtfiCoreModel {
  private readonly held = new Map<string, Map<string, HeldRecord>>(
    RECORD_COLLECTIONS.map((collection) => [collection, new Map()]),
  );
  private readonly runs = new Map<string, { kind: string; done: boolean; sent: Set<string> }>();
  private readonly sacramentDatesByPersonRef = new Map<string, Set<string>>();

  answer(method: string, path: string, body: unknown): CoreAnswer {
    const integrationPath = path.startsWith(INTEGRATION_PREFIX)
      ? path.slice(INTEGRATION_PREFIX.length)
      : null;

    if (integrationPath === null) return notFound();
    if (method === "GET" && integrationPath === "counts") return this.counts();
    if (method === "POST" && integrationPath === "reconcile") {
      return this.reconcile(body as ReconcilePageBody);
    }

    const [collection, ref, ...subPath] = integrationPath.split("/");
    const isSacramentsPath = collection === "people" && subPath.join("/") === "sacraments";

    if (method === "PUT" && ref && isSacramentsPath) return this.putSacraments(ref, body);

    const rule = CORE_RECORD_RULES_BY_COLLECTION.get(collection ?? "");

    if (method !== "PUT" || !rule || !ref || subPath.length > 0) return notFound();

    const record = rule.schema.safeParse(body);

    if (!record.success) return validationFailedOf(record.error.issues);

    return this.put(collection, ref, rule, record.data);
  }

  private putSacraments(personRef: string, body: unknown): CoreAnswer {
    const dates = coreSacramentDates.safeParse(body);

    if (!dates.success) return validationFailedOf(dates.error.issues);

    const heldDates = this.sacramentDatesByPersonRef.get(personRef) ?? new Set<string>();
    const sentDates = new Set(dates.data.sacraments.map(({ kind, date }) => `${kind}:${date}`));
    const newDates = [...sentDates].filter((date) => !heldDates.has(date));

    newDates.forEach((date) => heldDates.add(date));
    this.sacramentDatesByPersonRef.set(personRef, heldDates);

    return { status: 200, body: { person_ref: personRef, added: newDates.length, waiting: false } };
  }

  private put(
    collection: string,
    ref: string,
    rule: CoreRecordRule,
    { updated_at: updatedAt, deleted }: CoreRecordChange,
  ): CoreAnswer {
    const records = this.heldRecordsOf(collection);
    const before = records.get(ref);
    const applied = before === undefined || Date.parse(updatedAt) > Date.parse(before.updatedAt);

    if (applied) records.set(ref, { updatedAt, deleted: deleted === true });

    return {
      status: 200,
      body: {
        [rule.refFieldOfAnswer]: ref,
        applied,
        state: applied ? (deleted ? "archived" : "active") : null,
      },
    };
  }

  forgetRecords(collection: string, refs: string[]): void {
    const records = this.heldRecordsOf(collection);

    refs.forEach((ref) => records.delete(ref));
  }

  private heldRecordsOf(collection: string): Map<string, HeldRecord> {
    const records = this.held.get(collection) ?? new Map<string, HeldRecord>();

    this.held.set(collection, records);

    return records;
  }

  private counts(): CoreAnswer {
    return {
      status: 200,
      body: Object.fromEntries(
        RECORD_COLLECTIONS.map((collection) => [collection, this.held.get(collection)?.size ?? 0]),
      ),
    };
  }

  private reconcile(page: ReconcilePageBody): CoreAnswer {
    const records = this.held.get(COLLECTION_OF_RECONCILE_KIND[page.kind] ?? "");
    const run = this.runs.get(page.run_id) ?? { kind: page.kind, done: false, sent: new Set() };

    if (!records || run.done || run.kind !== page.kind) {
      return { status: 409, body: coreErrorOf("conflict", "The run is finished or of another kind") };
    }

    this.runs.set(page.run_id, run);
    page.items.forEach((item) => run.sent.add(item.ref));
    const missing = page.items.filter((item) => !records.has(item.ref)).map((item) => item.ref);
    const stale = page.items
      .filter((item) => {
        const held = records.get(item.ref);

        return held !== undefined && Date.parse(held.updatedAt) < Date.parse(item.updated_at);
      })
      .map((item) => item.ref);

    if (!page.last_page) return { status: 200, body: { missing, stale, extra: null, done: false } };

    run.done = true;
    const extra = [...records.entries()]
      .filter(([ref, held]) => !held.deleted && !run.sent.has(ref))
      .map(([ref]) => ref);

    return { status: 200, body: { missing, stale, extra, done: true } };
  }
}

function notFound(): CoreAnswer {
  return { status: 404, body: coreErrorOf("not_found", "No such route") };
}

export function coreErrorOf(
  code: string,
  message: string,
  details: Record<string, unknown> = {},
): unknown {
  return { error: { code, message, details }, request_id: `req_${randomUUID()}` };
}

function validationFailedOf(issues: z.core.$ZodIssue[]): CoreAnswer {
  return {
    status: UNPROCESSABLE_CONTENT,
    body: coreErrorOf("validation_failed", "A field is invalid", {
      fields: issues.map((issue) => ({
        field: issue.path.join("."),
        problems: [issue.message],
      })),
    }),
  };
}

export async function startFakeKhenEtfiCore(): Promise<FakeKhenEtfiCore> {
  const received: RequestReceivedByCore[] = [];
  const model = new KhenEtfiCoreModel();
  let scriptedAnswer: CoreAnswer | null = null;
  const scriptedAnswersByPath = new Map<string, CoreAnswer>();
  const nextAnswers: CoreAnswer[] = [];
  const reconcileAnswersByKind = new Map<string, CoreAnswer>();
  const scriptedReconcileAnswerOf = (method: string, path: string, body: unknown) =>
    method === "POST" && path === RECONCILE_PATH
      ? reconcileAnswersByKind.get((body as ReconcilePageBody).kind)
      : undefined;

  const server = createServer((request, response) => {
    const chunks: Buffer[] = [];

    request.on("data", (chunk: Buffer) => chunks.push(chunk));
    request.on("end", () => {
      const rawBody = Buffer.concat(chunks).toString("utf8");
      const method = request.method ?? "";
      const path = request.url ?? "";
      const body = rawBody ? JSON.parse(rawBody) : undefined;
      const answer = nextAnswers.shift() ??
        scriptedAnswersByPath.get(path) ??
        scriptedReconcileAnswerOf(method, path, body) ??
        scriptedAnswer ??
        model.answer(method, path, body);

      received.push({ method, path, headers: request.headers, body, answer });

      setTimeout(() => {
        response.writeHead(answer.status, {
          "content-type": "application/json",
          ...answer.headers,
        });
        response.end(JSON.stringify(answer.body ?? {}));
      }, answer.delayMs ?? 0);
    });
  });

  await new Promise<void>((resolve) => server.listen(0, "127.0.0.1", resolve));
  const { port } = server.address() as AddressInfo;

  return {
    baseUrl: `http://127.0.0.1:${port}`,
    received,
    answerWith(nextAnswer) {
      scriptedAnswer = nextAnswer;
    },
    answerPathWith(path, pathAnswer) {
      if (pathAnswer === null) {
        scriptedAnswersByPath.delete(path);
      } else {
        scriptedAnswersByPath.set(path, pathAnswer);
      }
    },
    answerNextRequestsWith(...answers) {
      nextAnswers.push(...answers);
    },
    answerReconcilePagesOfKindWith(kind, kindAnswer) {
      if (kindAnswer === null) {
        reconcileAnswersByKind.delete(kind);
      } else {
        reconcileAnswersByKind.set(kind, kindAnswer);
      }
    },
    acceptedBodiesPutTo(path) {
      return received
        .filter((request) =>
          request.method === "PUT" &&
          request.path === path &&
          request.answer.status < FIRST_CLIENT_ERROR
        )
        .map((request) => request.body);
    },
    putPaths() {
      return received
        .filter((request) => request.method === "PUT")
        .map((request) => request.path);
    },
    reconcilePages() {
      return received
        .filter((request) => request.method === "POST" && request.path === RECONCILE_PATH)
        .map((request) => ({ body: request.body as ReconcilePageBody, answer: request.answer }));
    },
    forgetRecords(collection, refs) {
      model.forgetRecords(collection, refs);
    },
    close() {
      server.closeAllConnections();

      return new Promise((resolve) => server.close(() => resolve()));
    },
  };
}

export function personPath(personId: string): string {
  return `/v1/integration/people/${personId}`;
}

export async function closedLocalhostUrl(): Promise<string> {
  const server = createServer();

  await new Promise<void>((resolve) => server.listen(0, "127.0.0.1", resolve));
  const { port } = server.address() as AddressInfo;
  await new Promise((resolve) => server.close(resolve));

  return `http://127.0.0.1:${port}`;
}
