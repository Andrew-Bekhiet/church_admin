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
trap tear_down EXIT INT TERM

export_master_hasura

echo "migrating a fresh database with master's Hasura ($MASTER_REF)..." >&2
snapshot_compose down --volumes --remove-orphans >/dev/null 2>&1 || true
snapshot_compose up --detach --build --wait snapshot_postgres snapshot_hasura >&2

# Master's services seed draws random ids; the branch's copy pins them, and
# the fixture refers to those ids.
for seed in "$app_dir"/priv/repo/seeds/*.sql "$fixture"; do
  snapshot_compose exec -T snapshot_postgres psql --username postgres --dbname church_admin \
    --set ON_ERROR_STOP=1 --quiet <"$seed" >&2
done

snapshot_compose exec -T snapshot_postgres pg_dump --username postgres --dbname church_admin \
  --format custom >"$out"
echo "wrote $out" >&2
