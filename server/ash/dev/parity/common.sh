# Shared settings of the dev/parity scripts; sourced, never run.
# PARITY_PROJECT names the compose projects (default church-admin-ash-parity);
# the PARITY_*_PORT variables move the published ports.

# Reports, manifests and dumps quote real people's rows.
umask 077

app_dir="$(cd "$(dirname "$0")/../.." && pwd)"
parity_dir="$app_dir/dev/parity"
repo_root="${PARITY_REPO_ROOT:-$(git -C "$app_dir" rev-parse --show-toplevel 2>/dev/null || true)}"

export MASTER_REF="${MASTER_REF:-a46870a661e1dc52a430c8b4acd5f924c9730b6c}"
export PARITY_PROJECT="${PARITY_PROJECT:-church-admin-ash-parity}"
export PARITY_TWIN_A_DB_PORT="${PARITY_TWIN_A_DB_PORT:-55522}"
export PARITY_TWIN_B_DB_PORT="${PARITY_TWIN_B_DB_PORT:-55523}"
export PARITY_SNAPSHOT_DB_PORT="${PARITY_SNAPSHOT_DB_PORT:-55524}"
export PARITY_TWIN_A_HASURA_PORT="${PARITY_TWIN_A_HASURA_PORT:-55590}"
PARITY_DB_PASSWORD=church-admin-ash-parity
PARITY_HASURA_SECRET=church-admin-ash-parity

case "$PARITY_PROJECT" in
  church-admin-ash-parity*) ;;
  *)
    echo "PARITY_PROJECT must start with church-admin-ash-parity" >&2
    exit 64
    ;;
esac

# The twins receive production dumps, so they may only run on this machine's
# daemon; a remote context or DOCKER_HOST would stream the dump to that host.
docker_endpoint="${DOCKER_HOST:-$(docker context inspect --format '{{.Endpoints.docker.Host}}' 2>/dev/null || true)}"
case "$docker_endpoint" in
  unix://*) ;;
  *)
    echo "dev/parity runs only against a local Docker daemon (a unix:// socket), not '${docker_endpoint:-no endpoint}':" \
      "unset DOCKER_HOST or switch to a local docker context" >&2
    exit 64
    ;;
esac

work_dir="$(mktemp -d)"
export HASURA_DIR="$work_dir/server/hasura"

absolute_path() { echo "$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"; }

parity_compose() {
  compose_project="$1"
  shift
  docker compose --project-name "$compose_project" --file "$parity_dir/compose.yml" "$@"
}

export_master_hasura() {
  git -C "$repo_root" archive "$MASTER_REF" server/hasura | tar -x -C "$work_dir"
}
