import axios, { AxiosResponse, isAxiosError } from "axios";
import { errorMessageOf } from "../pure/error_message_of";
import { hasuraAdminSecret, hasuraServer } from "../secrets";

export interface HasuraRequest {
  query: string;
  variables: object;
  operationName: string;
  asUser?: string;
  asRole?: string;
}

export interface HasuraGraphqlError {
  message: string;
  extensions?: { code?: string };
}

/** Hasura answered, but with errors or without data. `graphqlErrors` is empty in the second case. */
export class HasuraRefusal extends Error {
  constructor(readonly graphqlErrors: HasuraGraphqlError[]) {
    super(`Hasura rejected the request: ${JSON.stringify(graphqlErrors)}`);
  }
}

/**
 * The only way to Hasura. Throws a `HasuraRefusal` when Hasura refuses and a plain `Error` when it
 * does not answer, so a failure never reads as "nothing found".
 */
export async function hasuraDataOrThrow(
  request: HasuraRequest,
): Promise<AxiosResponse["data"]> {
  const answer = (await responseOrThrow(request)).data;

  if (answer?.errors || !answer?.data) throw new HasuraRefusal(answer?.errors ?? []);

  return answer.data;
}

async function responseOrThrow(
  { query, variables, operationName, asUser, asRole }: HasuraRequest,
): Promise<AxiosResponse> {
  try {
    return await axios.post(
      hasuraServer.value(),
      JSON.stringify({ query, variables, operationName }),
      {
        headers: {
          "content-type": "application/json",
          "x-hasura-admin-secret": hasuraAdminSecret.value(),
          "x-hasura-role": asRole ?? "admin",
          ...(asUser ? { "x-hasura-user-id": asUser } : {}),
        },
      },
    );
  } catch (e) {
    throw errorWithoutRequestHeaders(e, operationName);
  }
}

/** Has no `cause`: callers log what they catch, and the axios error carries the admin secret. */
function errorWithoutRequestHeaders(error: unknown, operationName: string): Error {
  const code = isAxiosError(error) && error.code ? ` (${error.code})` : "";

  return new Error(`Hasura request ${operationName} failed${code}: ${errorMessageOf(error)}`);
}
