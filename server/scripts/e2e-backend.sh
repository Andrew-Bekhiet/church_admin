#!/usr/bin/env bash
# Hermetic backend for end-to-end runs: its own compose project, a fresh
# database, and a demo- Firebase project so the emulators can never reach real resources.
set -euo pipefail

server_dir="$(cd "$(dirname "$0")/.." && pwd)"
functions_dir="$server_dir/firebase/functions"

project_id=demo-church-admin
auth_url="http://localhost:9099"
hasura_url="http://localhost:8080"

admin_email="${E2E_ADMIN_EMAIL:-admin@e2e.test}"
admin_password="${E2E_ADMIN_PASSWORD:-Harness_Passw0rd}"

start_docker_compose() {
  docker compose \
    --project-directory "$server_dir" \
    --env-file "$server_dir/e2e/backend.env" \
    -f "$server_dir/docker-compose.yml" \
    -f "$server_dir/docker-compose.e2e.yml" \
    -p church-admin-e2e \
    "$@"
}

ensure_functions_env_exist() {
  [ -f "$functions_dir/.env.local" ] || cp "$functions_dir/example.env.local" "$functions_dir/.env.local"
  [ -f "$functions_dir/.secret.local" ] || cp "$functions_dir/example.secrets.local" "$functions_dir/.secret.local"
}

wait_for() {
  local description="$1" attempts="$2"
  shift 2

  for _ in $(seq 1 "$attempts"); do
    if "$@" >/dev/null 2>&1; then return 0; fi
    sleep 2
  done

  echo "Timed out waiting for $description" >&2
  start_docker_compose logs --tail 80 firebase-emulators >&2

  return 1
}

sign_up_hook_registered() {
  curl -fsS "$auth_url/identitytoolkit.googleapis.com/v2/projects/$project_id/config" \
    -H 'Authorization: Bearer owner' |
    jq -e '.blockingFunctions.triggers.beforeCreate.functionUri'
}

sign_up() {
  curl -fsS -X POST "$auth_url/identitytoolkit.googleapis.com/v1/accounts:signUp?key=e2e" \
    -H 'Content-Type: application/json' \
    -d "{\"email\":\"$1\",\"password\":\"$2\",\"returnSecureToken\":true}"
}

hasura_admin_secret() {
  grep '^HASURA_GRAPHQL_ADMIN_SECRET=' "$server_dir/e2e/backend.env" | cut -d= -f2-
}

hasura_admin_query() {
  curl -fsS "$hasura_url/v1/graphql" \
    -H 'Content-Type: application/json' \
    -H "x-hasura-admin-secret: $(hasura_admin_secret)" \
    -d "$(jq -n --arg q "$1" '{query: $q}')"
}

hasura_run_sql_file() {
  curl -fsS "$hasura_url/v2/query" \
    -H 'Content-Type: application/json' \
    -H "x-hasura-admin-secret: $(hasura_admin_secret)" \
    -d "$(jq -n --rawfile sql "$1" '{type: "run_sql", args: {source: "default", sql: $sql}}')"
}

up() {
  ensure_functions_env_exist

  start_docker_compose config --images | while read -r image; do
    docker image inspect "$image" >/dev/null 2>&1 || { start_docker_compose build; break; }
  done

  start_docker_compose down --remove-orphans
  docker volume rm -f church-admin-e2e_pgdata >/dev/null
  start_docker_compose up -d --no-build --wait postgres local-unsigned-jwt-verifier hasura firebase-emulators
  start_docker_compose --profile plant_seeds run --rm seed

  wait_for "the auth emulator to register the sign-up hook" 150 sign_up_hook_registered

  sign_up "$admin_email" "$admin_password" >/dev/null

  hasura_admin_query "{ authUsersData(where: {email: {_eq: \"$admin_email\"}, authId: {_isNull: false}}) { uid } }" |
    jq -e '.data.authUsersData | length == 1' >/dev/null ||
    { echo "The blocking function did not create the admin user" >&2; exit 1; }

  hasura_run_sql_file "$server_dir/e2e/snapshot_seeded_state.sql" >/dev/null

  echo "Backend ready. Admin: $admin_email / $admin_password (project $project_id)"
}

case "${1:-up}" in
  up) up ;;
  down) start_docker_compose down -v --remove-orphans ;;
  logs) shift; start_docker_compose logs "$@" ;;
  compose) shift; start_docker_compose "$@" ;;
  *) echo "usage: $0 [up|down|logs|compose ...]" >&2; exit 64 ;;
esac
