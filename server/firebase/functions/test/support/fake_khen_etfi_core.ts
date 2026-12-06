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
}

export interface FakeKhenEtfiCore {
  baseUrl: string;
  received: RequestReceivedByCore[];
  answerWith(answer: CoreAnswer | null): void;
  answerPathWith(path: string, answer: CoreAnswer | null): void;
  acceptedBodiesPutTo(path: string): unknown[];
  close(): Promise<void>;
}

const INTEGRATION_PREFIX = "/v1/integration/";
const UNPROCESSABLE_CONTENT = 422;
const FIRST_CLIENT_ERROR = 400;

class KhenEtfiCoreModel {
  private readonly acceptedUpdatedAtByPath = new Map<string, string>();
  private readonly sacramentDatesByPersonRef = new Map<string, Set<string>>();

  answer(method: string, path: string, body: unknown): CoreAnswer {
    const [collection, ref, ...subPath] = path.startsWith(INTEGRATION_PREFIX)
      ? path.slice(INTEGRATION_PREFIX.length).split("/")
      : [];
    const isSacramentsPath = collection === "people" && subPath.join("/") === "sacraments";

    if (method === "PUT" && ref && isSacramentsPath) return this.putSacraments(ref, body);

    const rule = CORE_RECORD_RULES_BY_COLLECTION.get(collection ?? "");

    if (method !== "PUT" || !rule || !ref || subPath.length > 0) {
      return { status: 404, body: coreErrorOf("not_found", "No such route") };
    }

    const record = rule.schema.safeParse(body);

    if (!record.success) return validationFailedOf(record.error.issues);

    return this.put(path, ref, rule, record.data);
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
    path: string,
    ref: string,
    rule: CoreRecordRule,
    { updated_at: updatedAt, deleted }: CoreRecordChange,
  ): CoreAnswer {
    const acceptedUpdatedAt = this.acceptedUpdatedAtByPath.get(path);
    const applied = acceptedUpdatedAt === undefined ||
      Date.parse(updatedAt) > Date.parse(acceptedUpdatedAt);

    if (applied) this.acceptedUpdatedAtByPath.set(path, updatedAt);

    return {
      status: 200,
      body: {
        [rule.refFieldOfAnswer]: ref,
        applied,
        state: applied ? (deleted ? "archived" : "active") : null,
      },
    };
  }
}

function coreErrorOf(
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

  const server = createServer((request, response) => {
    const chunks: Buffer[] = [];

    request.on("data", (chunk: Buffer) => chunks.push(chunk));
    request.on("end", () => {
      const rawBody = Buffer.concat(chunks).toString("utf8");
      const method = request.method ?? "";
      const path = request.url ?? "";
      const body = rawBody ? JSON.parse(rawBody) : undefined;
      const answer = scriptedAnswersByPath.get(path) ??
        scriptedAnswer ??
        model.answer(method, path, body);

      received.push({ method, path, headers: request.headers, body, answer });

      setTimeout(() => {
        response.writeHead(answer.status, { "content-type": "application/json" });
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
    acceptedBodiesPutTo(path) {
      return received
        .filter((request) =>
          request.method === "PUT" &&
          request.path === path &&
          request.answer.status < FIRST_CLIENT_ERROR
        )
        .map((request) => request.body);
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
