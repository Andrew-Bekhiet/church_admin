import { IncomingHttpHeaders, createServer } from "node:http";
import { AddressInfo } from "node:net";

export interface RequestReceivedByCore {
  method: string;
  path: string;
  headers: IncomingHttpHeaders;
  body: unknown;
}

export interface CoreAnswer {
  status: number;
  body?: unknown;
  delayMs?: number;
}

export interface FakeKhenEtfiCore {
  baseUrl: string;
  received: RequestReceivedByCore[];
  answerWith(answer: CoreAnswer): void;
  answerPathWith(path: string, answer: CoreAnswer | null): void;
  bodiesPutTo(path: string): unknown[];
  close(): Promise<void>;
}

export async function startFakeKhenEtfiCore(): Promise<FakeKhenEtfiCore> {
  const received: RequestReceivedByCore[] = [];
  let answer: CoreAnswer = { status: 200, body: { applied: true } };
  const answersByPath = new Map<string, CoreAnswer>();

  const server = createServer((request, response) => {
    const chunks: Buffer[] = [];

    request.on("data", (chunk: Buffer) => chunks.push(chunk));
    request.on("end", () => {
      const rawBody = Buffer.concat(chunks).toString("utf8");

      received.push({
        method: request.method ?? "",
        path: request.url ?? "",
        headers: request.headers,
        body: rawBody ? JSON.parse(rawBody) : undefined,
      });

      const { status, body, delayMs } = answersByPath.get(request.url ?? "") ?? answer;

      setTimeout(() => {
        response.writeHead(status, { "content-type": "application/json" });
        response.end(JSON.stringify(body ?? {}));
      }, delayMs ?? 0);
    });
  });

  await new Promise<void>((resolve) => server.listen(0, "127.0.0.1", resolve));
  const { port } = server.address() as AddressInfo;

  return {
    baseUrl: `http://127.0.0.1:${port}`,
    received,
    answerWith(nextAnswer) {
      answer = nextAnswer;
    },
    answerPathWith(path, pathAnswer) {
      if (pathAnswer === null) {
        answersByPath.delete(path);
      } else {
        answersByPath.set(path, pathAnswer);
      }
    },
    bodiesPutTo(path) {
      return received
        .filter((request) => request.method === "PUT" && request.path === path)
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
