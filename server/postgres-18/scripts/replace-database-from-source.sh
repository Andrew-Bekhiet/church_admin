#!/usr/bin/env bash
# Run inside the target Postgres container, as a superuser over the local socket. Prints no row data.
set -euo pipefail

source_url="${1:?usage: $0 <source-postgres-url>}"
target_db="${POSTGRES_DB:-church_admin}"
scripts_dir="$(cd "$(dirname "$0")" && pwd)"
work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

step() { echo "==> $*" >&2; }

source_has_timescaledb=$(psql -X -At -d "$source_url" \
  -c "select exists (select from pg_extension where extname like 'timescaledb%')")
if [ "$source_has_timescaledb" = t ]; then
  echo "The source still has a timescaledb extension; drop it there first." >&2
  exit 1
fi

target_client_sessions=$(psql -X -At -d postgres -v db="$target_db" <<'SQL'
select count(*) from pg_stat_activity
where datname = :'db' and backend_type = 'client backend';
SQL
)
if [ "$target_client_sessions" != 0 ]; then
  echo "$target_db has $target_client_sessions client sessions, so something may be using it. Disconnect them first." >&2
  exit 1
fi

step "Dumping roles and $target_db from the source"
pg_dumpall --dbname="$source_url" --roles-only > "$work_dir/roles.sql"
pg_dump --dbname="$source_url" --format=custom --file="$work_dir/db.dump"

step "Creating source roles missing here, leaving existing roles' attributes and passwords alone"
psql -X -At -d postgres -c "select rolname from pg_roles" > "$work_dir/existing_roles.txt"
awk 'NR == FNR { existing[$0] = 1; next }
     /^(CREATE ROLE |ALTER ROLE [^ ]+ WITH )/ { name = $3; sub(/;$/, "", name); gsub(/"/, "", name); if (name in existing) next }
     { print }' "$work_dir/existing_roles.txt" "$work_dir/roles.sql" > "$work_dir/missing_roles.sql"
psql -X -q -v ON_ERROR_STOP=1 -d postgres -f "$work_dir/missing_roles.sql" > /dev/null

step "Recreating $target_db and restoring it"
dropdb --force --if-exists "$target_db"
createdb --template=template0 "$target_db"
# The archive emits ALTER DATABASE/ROLE ... SET (search_path, jit) only under --create, which would also copy the source's locale.
{ pg_restore --create --schema-only --file=- "$work_dir/db.dump" | grep -E '^ALTER (DATABASE|ROLE) .* SET ' || true; } > "$work_dir/database_and_role_settings.sql"
psql -X -q -v ON_ERROR_STOP=1 -d "$target_db" -f "$work_dir/database_and_role_settings.sql"
pg_restore --dbname="$target_db" --exit-on-error --single-transaction "$work_dir/db.dump"
vacuumdb --analyze-only --quiet --dbname="$target_db"

step "Printing the catalog of $target_db"
psql -X -q -d "$target_db" -f "$scripts_dir/catalog-summary.sql"

step "Comparing per-table row counts"
psql -X -q -At -F $'\t' -d "$source_url" -f "$scripts_dir/table-row-counts.sql" > "$work_dir/source_counts.tsv"
psql -X -q -At -F $'\t' -d "$target_db" -f "$scripts_dir/table-row-counts.sql" > "$work_dir/target_counts.tsv"
if diff "$work_dir/source_counts.tsv" "$work_dir/target_counts.tsv" > "$work_dir/counts.diff"; then
  echo "Row counts match in all $(wc -l < "$work_dir/target_counts.tsv") tables." >&2
else
  echo "Row counts differ (table, count). Expected only if the source took writes during the dump:" >&2
  cat "$work_dir/counts.diff" >&2
  exit 2
fi
