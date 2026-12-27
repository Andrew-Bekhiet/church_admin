import { createServer } from "node:http";
import { AddressInfo } from "node:net";
import axios from "axios";

export type HasuraFault = "unreachable" | "refused" | "answered without data";

export const HASURA_REFUSAL = [{ message: "refused by the test" }];

const answerByFault = {
  "refused": { errors: HASURA_REFUSAL },
  "answered without data": {},
};

const EVERY_OPERATION = "*";

/** Stands between the functions and the real Hasura and fails only the operations it is given. */
export async function whileHasuraFails<T>(
  faultByOperation: Partial<Record<string, HasuraFault>>,
  work: () => Promise<T>,
): Promise<T> {
  const realHasura = process.env.HASURA_SERVER!;
  const server = createServer(async (request, response) => {
    const chunks: Buffer[] = [];
    for await (const chunk of request) chunks.push(chunk);
    const body = JSON.parse(Buffer.concat(chunks).toString("utf8"));
    const fault = faultByOperation[body.operationName] ?? faultByOperation[EVERY_OPERATION];

    if (fault === "unreachable") {
      request.socket.destroy();

      return;
    }

    const answer = fault
      ? answerByFault[fault]
      : (await axios.post(realHasura, body, {
        headers: Object.fromEntries(
          Object.entries(request.headers).filter(([name]) => name.startsWith("x-hasura-")),
        ),
      })).data;

    response.writeHead(200, { "content-type": "application/json" });
    response.end(JSON.stringify(answer));
  });

  await new Promise<void>((resolve) => server.listen(0, "127.0.0.1", resolve));
  process.env.HASURA_SERVER = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;

  try {
    return await work();
  } finally {
    process.env.HASURA_SERVER = realHasura;
    server.closeAllConnections();
    await new Promise((resolve) => server.close(resolve));
  }
}

export function whileHasuraIsUnreachable<T>(work: () => Promise<T>): Promise<T> {
  return whileHasuraFails({ [EVERY_OPERATION]: "unreachable" }, work);
}

export function whileHasuraRefusesEverything<T>(work: () => Promise<T>): Promise<T> {
  return whileHasuraFails({ [EVERY_OPERATION]: "refused" }, work);
}
