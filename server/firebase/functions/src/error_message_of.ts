/** Log this, never the error itself: an axios error's config carries the Hasura admin secret. */
export function errorMessageOf(error: unknown): string {
  return error instanceof Error ? error.message : String(error);
}
