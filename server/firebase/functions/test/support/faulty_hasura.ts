import { HttpResponse, http } from "msw/http";
import { network } from "./network";

export type HasuraFault = "unreachable" | "refused" | "answered without data" | "answered 500";

export const HASURA_REFUSAL = [{ message: "refused by the test" }];

const answerByFault: Record<HasuraFault, () => Response> = {
  "unreachable": () => HttpResponse.error(),
  "refused": () => HttpResponse.json({ errors: HASURA_REFUSAL }),
  "answered without data": () => HttpResponse.json({}),
  "answered 500": () => new HttpResponse(null, { status: 500 }),
};

const EVERY_OPERATION = "*";

export interface HasuraRequestBody {
  operationName: string;
  variables: Record<string, unknown>;
}

/** Fails only the operations it is given; every other one reaches the real Hasura. */
export function whileHasuraFails<T>(
  faultByOperation: Partial<Record<string, HasuraFault>>,
  work: () => Promise<T>,
): Promise<T> {
  return whileInterceptingHasura(({ operationName }) => {
    const fault = faultByOperation[operationName] ?? faultByOperation[EVERY_OPERATION];

    return fault && answerByFault[fault]();
  }, work);
}

export function whileHasuraIsUnreachable<T>(work: () => Promise<T>): Promise<T> {
  return whileHasuraFails({ [EVERY_OPERATION]: "unreachable" }, work);
}

export function whileHasuraRefusesEverything<T>(work: () => Promise<T>): Promise<T> {
  return whileHasuraFails({ [EVERY_OPERATION]: "refused" }, work);
}

export async function hasuraRequestsDuring(work: () => Promise<unknown>): Promise<HasuraRequestBody[]> {
  const requests: HasuraRequestBody[] = [];

  await whileInterceptingHasura((body) => {
    requests.push(body);

    return undefined;
  }, work);

  return requests;
}

function whileInterceptingHasura<T>(
  answerUnlessReal: (body: HasuraRequestBody) => Response | undefined,
  work: () => Promise<T>,
): Promise<T> {
  return network.boundary(() => {
    network.use(
      http.post(process.env.HASURA_SERVER!, async ({ request }) =>
        answerUnlessReal(await request.clone().json() as HasuraRequestBody)),
    );

    return work();
  })();
}
