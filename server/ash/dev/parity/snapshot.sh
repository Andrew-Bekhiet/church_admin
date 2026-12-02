#!/bin/sh
# Builds a development stand-in for a production snapshot: master's Hasura
# (MASTER_REF) migrates a fresh database and applies its metadata, then the
# reference seeds and FIXTURE (default: the seed generator's small fixture) are
# loaded, and the database is written to OUT as a pg_dump custom-format file,
# the same kind of file the maintainer takes from production.
#
#   dev/parity/snapshot.sh OUT.dump [FIXTURE.sql]
set -eu

. "$(dirname "$0")/common.sh"

if [ "$#" -lt 1 ]; then
  echo "usage: $0 OUT.dump [FIXTURE.sql]" >&2
  exit 64
fi
out="$(absolute_path "$1")"
fixture="$(absolute_path "${2:-$app_dir/priv/repo/seeds/generated/small.sql}")"
project="$PARITY_PROJECT-snapshot"

snapshot_compose() { parity_compose "$project" --profile snapshot "$@"; }

tear_down() {
  snapshot_compose down --volumes --remove-orphans >/dev/null 2>&1 || true
  rm -rf "$work_dir"
}
trap tear_down EXIT
trap 'exit 130' INT TERM

export_master_hasura

echo "migrating a fresh database with master's Hasura ($MASTER_REF)..." >&2
snapshot_compose down --volumes --remove-orphans >/dev/null 2>&1 || true
snapshot_compose up --detach --build --wait snapshot_postgres snapshot_hasura >&2

snapshot_psql() {
  snapshot_compose exec -T snapshot_postgres psql --username postgres --dbname church_admin \
    --set ON_ERROR_STOP=1 --quiet "$@"
}

load_started_at="$(snapshot_psql --tuples-only --no-align --command "select now()")"
for seed in "$app_dir"/priv/repo/seeds/*.sql "$fixture"; do
  snapshot_psql <"$seed" >&2
done

# Master's triggers log an edit for every row the load inserts, all stamped
# with the load's own time, so most records end on several equally latest
# edits and history.latest_edits picks one per query plan. The fixture brings
# its own edit history, dated before the load.
snapshot_psql --command "delete from history.edit_history where time >= '$load_started_at'" >&2

snapshot_compose exec -T snapshot_postgres pg_dump --username postgres --dbname church_admin \
  --format custom >"$out"
echo "wrote $out" >&2
