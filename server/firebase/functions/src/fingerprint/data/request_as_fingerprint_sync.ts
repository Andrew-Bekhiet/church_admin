import { hasuraDataOrThrow } from "../../platform/hasura/hasura_data_or_throw";

const FINGERPRINT_SYNC_ROLE = "fingerprint_sync";

export async function requestAsFingerprintSync(
  query: string,
  variables: object,
  operationName: string,
) {
  return await hasuraDataOrThrow({
    query,
    variables,
    operationName,
    asRole: FINGERPRINT_SYNC_ROLE,
  });
}
