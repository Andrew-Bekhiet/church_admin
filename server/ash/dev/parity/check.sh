#!/bin/sh
# Runs parity rules against twins that dev/parity/twins.sh brought up, writing
# each rule's CSV report into OUT_DIR (the directory given to `twins.sh up`).
# Extra arguments go to the rule's script (e.g. `--uid UID --root persons`
# for read). The query rule reads the cases dev/parity/export_query_cases.sh
# wrote into OUT_DIR. Exits with the worst rule's code: 0 every difference explained,
# 1 unexplained or stale, 2 harness failure.
#
#   dev/parity/check.sh RULE OUT_DIR [args]
#   RULE: preservation | read | query | write | timings | all (all leaves out timings)
set -u

. "$(dirname "$0")/common.sh"
trap 'rm -rf "$work_dir"' EXIT
trap 'exit 130' INT TERM

if [ "$#" -lt 2 ]; then
  echo "usage: $0 preservation|read|query|write|timings|all OUT_DIR [args]" >&2
  exit 64
fi
rule="$1"
out_dir="$(cd "$2" 2>/dev/null && pwd)" || {
  echo "OUT_DIR $2 is not a directory" >&2
  exit 64
}
shift 2

hasura_url="http://localhost:$PARITY_TWIN_A_HASURA_PORT/v1/graphql"

on_twin_b() {
  (cd "$app_dir" && MIX_ENV=dev DB_HOST=127.0.0.1 DB_NAME=church_admin DB_USER=postgres \
    DB_PORT="$PARITY_TWIN_B_DB_PORT" DB_PASSWORD="$PARITY_DB_PASSWORD" \
    mix run --no-start "$@")
}

# A rule exits 1 only after writing its report; exit 1 without one is a
# crash (a script that failed to compile, say), which is a harness failure.
run_rule() {
  report="$out_dir/$1.csv"
  rm -f "$report"
  dispatch_rule "$@"
  code=$?
  if [ "$code" -eq 1 ] && [ ! -f "$report" ]; then
    echo "rule $1 crashed before writing $report" >&2
    code=2
  fi
  return "$code"
}

dispatch_rule() {
  case "$1" in
    preservation)
      on_twin_b dev/parity/preservation.exs compare "$out_dir/preservation-before.json" \
        "$out_dir/preservation.csv"
      ;;
    read)
      shift
      on_twin_b dev/parity/read_parity.exs --hasura-url "$hasura_url" \
        --admin-secret "$PARITY_HASURA_SECRET" --out "$out_dir/read.csv" "$@"
      ;;
    query)
      shift
      on_twin_b dev/parity/query_parity.exs --hasura-url "$hasura_url" \
        --admin-secret "$PARITY_HASURA_SECRET" --cases-dir "$out_dir" --out "$out_dir/query.csv" "$@"
      ;;
    timings)
      shift
      on_twin_b dev/parity/query_parity.exs --hasura-url "$hasura_url" \
        --admin-secret "$PARITY_HASURA_SECRET" --cases-dir "$out_dir" --out "$out_dir/query.csv" \
        --timings "$out_dir/timings.csv" "$@"
      ;;
    write)
      shift
      on_twin_b dev/parity/write_parity.exs --hasura-url "$hasura_url" \
        --admin-secret "$PARITY_HASURA_SECRET" --out "$out_dir/write.csv" \
        --twin-a-port "$PARITY_TWIN_A_DB_PORT" --twin-b-port "$PARITY_TWIN_B_DB_PORT" \
        --master-ref "$MASTER_REF" --repo-root "$repo_root" "$@"
      ;;
    *)
      echo "unknown rule $1" >&2
      return 64
      ;;
  esac
}

worst=0
remember() {
  if [ "$1" -gt "$worst" ]; then worst="$1"; fi
}

case "$rule" in
  all)
    for each in preservation read query write; do
      echo "== rule: $each" >&2
      run_rule "$each"
      remember $?
    done
    ;;
  *)
    run_rule "$rule" "$@"
    remember $?
    ;;
esac

exit "$worst"
