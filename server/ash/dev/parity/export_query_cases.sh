#!/bin/sh
# Rule 3 input: writes every advanced-query case (the Patrol matrix's types,
# fields, operators and sorts, plus and/or/not combinations) as each client
# translates it: OUT_DIR/query-cases-master.jsonl from master's client
# (MASTER_REF, Hasura `where`/`orderBy`) and OUT_DIR/query-cases-branch.jsonl
# from this checkout's HEAD (Ash `filter`/`sort`). Both run the same exporter
# (dev/parity/query_cases/) in a `git archive` copy, never in a checkout.
# Needs fvm and the pinned Flutter.
#
#   dev/parity/export_query_cases.sh OUT_DIR
set -eu

. "$(dirname "$0")/common.sh"
trap 'rm -rf "$work_dir"' EXIT
trap 'exit 130' INT TERM

if [ "$#" -ne 1 ]; then
  echo "usage: $0 OUT_DIR" >&2
  exit 64
fi
mkdir -p "$1"
out_dir="$(cd "$1" && pwd)"

master_translation='return {
    "where": [for (final filter in where) filter.queryToJson()],
    "orderBy": [for (final order in orderBy) order.toSearchJson()],
  };'

branch_translation='return {
    "filter": const AshFilterTranslator().toFilterInput(where),
    "sort": const AshSortTranslator().toSortInput(orderBy),
  };'

# Master's matrix has no sample value for GenderOperator, so it never built the
# gender cases the branch's matrix builds; both get the branch's sample.
add_gender_sample_value() {
  python3 -c '
import sys
path = sys.argv[1]
matrix = open(path).read()
if "GenderOperator() =>" not in matrix:
    anchor = "      BooleanOperator() => true,\n"
    if anchor not in matrix:
        sys.exit("no BooleanOperator sample in " + path)
    matrix = matrix.replace(anchor, anchor + "      GenderOperator() => Gender.male,\n")
    open(path, "w").write(matrix)
' "$1"
}

export_cases() {
  ref="$1"
  name="$2"
  translation="$3"
  copy="$work_dir/$name"
  mkdir -p "$copy"
  git -C "$repo_root" archive "$ref" client packages .fvmrc | tar -x -C "$copy"
  add_gender_sample_value "$copy/client/patrol_test/support/advanced_query_matrix.dart"
  TRANSLATION="$translation" python3 -c '
import os, sys
template = open(sys.argv[1]).read()
open(sys.argv[2], "w").write(template.replace("  //TRANSLATE//", "  " + os.environ["TRANSLATION"]))
' "$parity_dir/query_cases/export_query_cases_test.dart.template" \
    "$copy/client/test/parity_export_query_cases_test.dart"

  (cd "$copy/client" && fvm flutter pub get >"$work_dir/$name-pub.log" 2>&1) || {
    tail -20 "$work_dir/$name-pub.log" >&2
    exit 2
  }
  run_exporter "$name"
}

run_exporter() {
  name="$1"
  copy="$work_dir/$name"
  (cd "$copy/client" && PARITY_CASES_OUT="$out_dir/query-cases-$name.jsonl" \
    fvm flutter test test/parity_export_query_cases_test.dart >"$work_dir/$name-test.log" 2>&1) || {
    tail -40 "$work_dir/$name-test.log" >&2
    exit 2
  }
  echo "$name: $(wc -l <"$out_dir/query-cases-$name.jsonl" | tr -d ' ') cases" >&2
}

export_cases "$MASTER_REF" master "$master_translation"
export_cases HEAD branch "$branch_translation"

# Second pass: combine only the single-filter cases both clients offer.
descriptions() { python3 -c 'import json,sys; [print(json.loads(l)["description"]) for l in open(sys.argv[1])]' "$1" | sort; }
descriptions "$out_dir/query-cases-master.jsonl" >"$work_dir/master.txt"
descriptions "$out_dir/query-cases-branch.jsonl" >"$work_dir/branch.txt"
comm -12 "$work_dir/master.txt" "$work_dir/branch.txt" >"$work_dir/shared.txt"
export PARITY_SHARED_CASES="$work_dir/shared.txt"
run_exporter master
run_exporter branch
