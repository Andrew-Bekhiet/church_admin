import { http } from "msw/http";
import { setupServer } from "msw/node";
import { passthrough } from "msw/utils/passthrough";
import { afterAll, beforeAll } from "vitest";

process.env.HASURA_SERVER ??= "http://localhost:8080/v1/graphql";

/** Only the local Hasura is real: a request to any host without a fake fails. */
export const network = setupServer(
  http.all(`${new URL(process.env.HASURA_SERVER).origin}/*`, () => passthrough()),
);

beforeAll(() => network.listen({ onUnhandledFrame: "error" }));
afterAll(() => network.close());
