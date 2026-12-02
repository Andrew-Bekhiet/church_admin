#!/bin/sh
# Starts the shadow twins from one snapshot (a pg_dump custom-format file):
# twin A is the snapshot served by master's Hasura (MASTER_REF), twin B is the
# same snapshot adopted and migrated by Ash. Both keep an untouched copy of
# their database as the template church_admin_snapshot, from which the write
# probe clones fresh databases. Before adoption, twin B's data manifest is
# written to OUT_DIR/preservation-before.json for rule 1, and once both are up,
# OUT_DIR/twins-identity and both twins name the snapshot, MASTER_REF and this
# checkout's commit, as `twins.sh identity SNAPSHOT.dump` prints them.
# `twins.sh verify` exits 0 only when the running twins and OUT_DIR were both
# built from SNAPSHOT.dump by this checkout.
#
#   dev/parity/twins.sh up SNAPSHOT.dump OUT_DIR
#   dev/parity/twins.sh identity SNAPSHOT.dump
#   dev/parity/twins.sh verify SNAPSHOT.dump OUT_DIR
#   dev/parity/twins.sh down
#   dev/parity/twins.sh psql a|b [psql args]
#
# Ports: twin A Postgres $PARITY_TWIN_A_DB_PORT, Hasura
# $PARITY_TWIN_A_HASURA_PORT; twin B Postgres $PARITY_TWIN_B_DB_PORT.
set -eu

. "$(dirname "$0")/common.sh"
trap 'rm -rf "$work_dir"' EXIT
trap 'exit 130' INT TERM

twins_compose() { parity_compose "$PARITY_PROJECT" --profile twins "$@"; }

twin_psql() {
  service="$1"
  shift
  twins_compose exec -T "$service" psql --username postgres --set ON_ERROR_STOP=1 --quiet "$@"
}

restore_snapshot() {
  service="$1"
  dump="$2"
  twin_psql "$service" --dbname postgres \
    --command "drop database if exists church_admin with (force)" \
    --command "drop database if exists church_admin_snapshot" \
    --command "create database church_admin template template0"

  if pg_restore_list "$service" <"$dump" | grep -q ' EXTENSION - timescaledb$'; then
    twin_psql "$service" --dbname church_admin \
      --command "create extension timescaledb" --command "select timescaledb_pre_restore()" >/dev/null
  fi

  twins_compose exec -T "$service" pg_restore --username postgres --dbname church_admin \
    --no-owner --no-privileges --exit-on-error <"$dump"

  twin_psql "$service" --dbname church_admin \
    --command "select timescaledb_post_restore() where exists (select from pg_extension where extname = 'timescaledb')" \
    --command "update cron.job set active = false" >/dev/null
}

pg_restore_list() {
  twins_compose exec -T "$1" pg_restore --list
}

keep_snapshot_template() {
  twin_psql "$1" --dbname postgres \
    --command "select pg_terminate_backend(pid) from pg_stat_activity where datname = 'church_admin' and pid <> pg_backend_pid()" \
    --command "create database church_admin_snapshot template church_admin strategy file_copy" >/dev/null
}

twins_identity() {
  checksum="$(shasum -a 256 <"$1")" || return 1
  echo "snapshot ${checksum%% *}"
  echo "master $MASTER_REF"
  echo "checkout $(git -C "$app_dir" rev-parse HEAD 2>/dev/null || echo unknown)"
}

stamp_identity() {
  printf '%s\n' "comment on database postgres is :'identity';" |
    twin_psql "$1" --dbname postgres --set identity="$2" >/dev/null
}

stamped_identity() {
  twin_psql "$1" --dbname postgres --no-align --tuples-only \
    --command "select shobj_description(oid, 'pg_database') from pg_database where datname = 'postgres'" \
    2>/dev/null
}

ash() {
  (cd "$app_dir" && MIX_ENV=dev DB_HOST=127.0.0.1 DB_NAME=church_admin DB_USER=postgres \
    DB_PORT="$PARITY_TWIN_B_DB_PORT" DB_PASSWORD="$PARITY_DB_PASSWORD" "$@")
}

case "${1:-}" in
  up)
    if [ "$#" -ne 3 ]; then
      echo "usage: $0 up SNAPSHOT.dump OUT_DIR" >&2
      exit 64
    fi
    dump="$(absolute_path "$2")"
    mkdir -p "$3"
    chmod 700 "$3"
    out_dir="$(cd "$3" && pwd)"
    rm -f "$out_dir/twins-identity"
    export_master_hasura

    twins_compose down --volumes --remove-orphans >/dev/null 2>&1 || true
    twins_compose up --detach --build --wait twin_a_postgres twin_b_postgres >&2

    echo "restoring the snapshot into both twins..." >&2
    restore_snapshot twin_a_postgres "$dump"
    restore_snapshot twin_b_postgres "$dump"

    echo "starting master's Hasura on twin A..." >&2
    keep_snapshot_template twin_a_postgres
    twins_compose up --detach --build --wait twin_a_hasura >&2

    echo "adopting and migrating twin B..." >&2
    ash mix run --no-start dev/parity/preservation.exs manifest "$out_dir/preservation-before.json" >&2
    ash mix church_admin.adopt_hasura_database >&2
    keep_snapshot_template twin_b_postgres
    twins_identity "$dump" >"$out_dir/twins-identity"
    stamp_identity twin_a_postgres "$(cat "$out_dir/twins-identity")"
    stamp_identity twin_b_postgres "$(cat "$out_dir/twins-identity")"
    echo "twins are up: Hasura http://localhost:$PARITY_TWIN_A_HASURA_PORT, twin B on port $PARITY_TWIN_B_DB_PORT" >&2
    ;;
  identity)
    if [ "$#" -ne 2 ]; then
      echo "usage: $0 identity SNAPSHOT.dump" >&2
      exit 64
    fi
    twins_identity "$2"
    ;;
  verify)
    if [ "$#" -ne 3 ]; then
      echo "usage: $0 verify SNAPSHOT.dump OUT_DIR" >&2
      exit 64
    fi
    expected="$(twins_identity "$2")"
    for built_by in "OUT_DIR:$(cat "$3/twins-identity" 2>/dev/null)" \
      "twin A:$(stamped_identity twin_a_postgres)" "twin B:$(stamped_identity twin_b_postgres)"; do
      if [ "${built_by#*:}" != "$expected" ]; then
        echo "${built_by%%:*} was not built from $2 by this checkout" >&2
        exit 1
      fi
    done
    ;;
  down)
    twins_compose down --volumes --remove-orphans
    ;;
  psql)
    shift
    twin="${1:-}"
    shift || true
    case "$twin" in
      a) twins_compose exec twin_a_postgres psql --username postgres --dbname church_admin "$@" ;;
      b) twins_compose exec twin_b_postgres psql --username postgres --dbname church_admin "$@" ;;
      *)
        echo "usage: $0 psql a|b [psql args]" >&2
        exit 64
        ;;
    esac
    ;;
  *)
    echo "usage: $0 up SNAPSHOT.dump OUT_DIR | identity SNAPSHOT.dump | verify SNAPSHOT.dump OUT_DIR | down | psql a|b [psql args]" >&2
    exit 64
    ;;
esac
