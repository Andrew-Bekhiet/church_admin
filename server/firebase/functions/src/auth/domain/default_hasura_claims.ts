export function defaultHasuraClaims(hasuraUID: string) {
  return {
    "x-hasura-user-id": hasuraUID,
    "x-hasura-default-role": "user",
    "x-hasura-allowed-roles": ["user"],
  };
}
