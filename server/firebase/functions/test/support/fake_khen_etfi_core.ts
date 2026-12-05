import { IncomingHttpHeaders, createServer } from "node:http";
import { AddressInfo } from "node:net";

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
  bodiesPutTo(path: string): unknown[];
  putPaths(): string[];
  reconcilePages(): ReconcilePageReceived[];
  close(): Promise<void>;
}

interface HeldRecord {
  updatedAt: string;
  deleted: boolean;
}

const INTEGRATION_PREFIX = "/v1/integration/";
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
  private readonly sacramentDates = new Map<string, Set<string>>();

  answer(method: string, path: string, body: unknown): CoreAnswer {
    const integrationPath = path.startsWith(INTEGRATION_PREFIX)
      ? path.slice(INTEGRATION_PREFIX.length)
      : null;

    if (integrationPath === null) return { status: 404 };
    if (method === "GET" && integrationPath === "counts") return this.counts();
    if (method === "POST" && integrationPath === "reconcile") {
      return this.reconcile(body as ReconcilePageBody);
    }

    const [collection, ref, sacraments] = integrationPath.split("/");

    if (method === "PUT" && sacraments === "sacraments") {
      const dates = (body as { sacraments: { kind: string; date: string }[] }).sacraments;
      const heldDates = this.sacramentDates.get(ref) ?? new Set<string>();
      const newDates = dates.map(({ kind, date }) => `${kind}:${date}`)
        .filter((date) => !heldDates.has(date));

      newDates.forEach((date) => heldDates.add(date));
      this.sacramentDates.set(ref, heldDates);

      return { status: 200, body: { person_ref: ref, added: newDates.length, waiting: false } };
    }

    const records = this.held.get(collection);

    if (method !== "PUT" || !records || ref === undefined) return { status: 404 };

    return this.put(records, ref, body as { updated_at: string; deleted?: boolean });
  }

  private put(
    records: Map<string, HeldRecord>,
    ref: string,
    { updated_at: updatedAt, deleted }: { updated_at: string; deleted?: boolean },
  ): CoreAnswer {
    const before = records.get(ref);
    const applied = before === undefined || Date.parse(updatedAt) > Date.parse(before.updatedAt);

    if (applied) records.set(ref, { updatedAt, deleted: deleted === true });

    return { status: 200, body: { ref, applied, state: applied ? "active" : null } };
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
      return { status: 409, body: { error: "conflict" } };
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

export async function startFakeKhenEtfiCore(): Promise<FakeKhenEtfiCore> {
  const received: RequestReceivedByCore[] = [];
  const model = new KhenEtfiCoreModel();
  let scriptedAnswer: CoreAnswer | null = null;
  const answersByPath = new Map<string, CoreAnswer>();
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
      const answer = nextAnswers.shift() ?? answersByPath.get(path) ??
        scriptedReconcileAnswerOf(method, path, body) ?? scriptedAnswer ?? model.answer(method, path, body);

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
        answersByPath.delete(path);
      } else {
        answersByPath.set(path, pathAnswer);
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
    bodiesPutTo(path) {
      return received
        .filter((request) => request.method === "PUT" && request.path === path)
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
