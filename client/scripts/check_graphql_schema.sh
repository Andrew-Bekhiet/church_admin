#!/usr/bin/env bash
# Boots Hasura from this commit's migrations and metadata and checks that every
# metadata object resolves, that client/lib/src/core/graphql/schema.graphql
# matches what it serves, and that the seeds load.
# Pass --write to overwrite the committed schema instead; the seeds are then
# left out.
set -euo pipefail

root=$(cd "$(dirname "$0")/../.." && pwd)

export POSTGRES_PASSWORD=schema-check
export HASURA_GRAPHQL_ADMIN_SECRET=schema-check
export POSTGRES_PORT=${POSTGRES_PORT:-25432}
export HASURA_PORT=${HASURA_PORT:-28080}
export HASURA_GRAPHQL_ENDPOINT="http://localhost:$HASURA_PORT"

compose=(docker compose --env-file /dev/null -f "$root/server/docker-compose.yml" -p church-admin-schema-check)
trap '"${compose[@]}" down -v --remove-orphans >/dev/null 2>&1' EXIT

fail_with_hasura_logs() {
  "${compose[@]}" logs --no-log-prefix --tail 40 hasura >&2
  echo "Hasura did not start; its log is above" >&2
  exit 1
}

check_metadata_is_consistent() {
  local answer
  answer=$(curl -fsS "$HASURA_GRAPHQL_ENDPOINT/v1/metadata" \
    -H 'Content-Type: application/json' \
    -H "x-hasura-admin-secret: $HASURA_GRAPHQL_ADMIN_SECRET" \
    -d '{"type": "get_inconsistent_metadata", "args": {}}')
  if jq -e '.is_consistent and .inconsistent_objects == []' <<<"$answer" >/dev/null; then return; fi

  echo "Hasura metadata names objects that the migrations do not provide:" >&2
  jq '.inconsistent_objects' <<<"$answer" >&2
  exit 1
}

"${compose[@]}" up -d --build --wait --wait-timeout 300 postgres hasura || fail_with_hasura_logs
check_metadata_is_consistent

if [ "${1:-}" = --write ]; then
  "$root/client/scripts/fetch_graphql_schema.sh"
else
  "$root/client/scripts/fetch_graphql_schema.sh" --check
  "${compose[@]}" --profile plant_seeds run --rm seed
fi
