#!/bin/sh
# Rule 6, the harness fails when a rule is broken on purpose. Each case
# applies one patch from dev/parity/self_test/ to a scratch copy of the app
# (never this checkout), runs one rule against the twins (dev/parity/twins.sh
# must be up) and passes only when that rule exits 1 and its report holds an
# unexpected difference matching the case's pattern (fields: case name, rule,
# rule arguments, grep -E pattern), which the unpatched copy must not report.
# Exits 0 when every case was caught, 1 when the harness missed one, 2 when a
# case could not run.
#
#   dev/parity/self_test.sh OUT_DIR
set -u

. "$(dirname "$0")/common.sh"

if [ "$#" -ne 1 ]; then
  echo "usage: $0 OUT_DIR" >&2
  exit 64
fi
mkdir -p "$1"
out_dir="$(cd "$1" && pwd)"
scratch="$work_dir/ash"
trap 'rm -rf "$work_dir"' EXIT
trap 'exit 130' INT TERM

cases="
read_drops_person_study_year_scope|read|--root persons|^unexpected,read,persons,extra_in_ash,
read_blanks_person_birthday|read|--root persons|^unexpected,read,persons,value_differs,[^,]*\.birthday,
read_widens_latest_call_scope|read|--root latestCalls|^unexpected,read,latestCalls,extra_in_ash,
read_widens_unapproved_own_person|read|--root persons|^unexpected,read,persons,extra_in_ash,[^,]*,unapproved/human:
write_skips_person_edit_history|write|--command updatePerson|^unexpected,write,updatePerson,row_only_in_hasura,in_scope\|history.edit_history
"

prepare_scratch_copy() {
  rm -rf "$scratch"
  mkdir -p "$scratch"
  (cd "$app_dir" && tar -c --exclude ./_build --exclude ./deps --exclude ./.elixir_ls .) |
    (cd "$scratch" && tar -x)
  ln -s "$app_dir/deps" "$scratch/deps"
  cp -Rpc "$app_dir/_build" "$scratch/_build" 2>/dev/null || cp -Rp "$app_dir/_build" "$scratch/_build"
}

run_rule_in_scratch() {
  scratch_rule="$1"
  scratch_args="$2"
  rule_dir="$3"
  rm -f "$rule_dir/$scratch_rule.csv"
  # shellcheck disable=SC2086
  PARITY_REPO_ROOT="$repo_root" "$scratch/dev/parity/check.sh" "$scratch_rule" "$rule_dir" \
    $scratch_args >"$rule_dir/run.log" 2>&1
  rule_code=$?
  if [ "$rule_code" -ge 2 ] || [ ! -f "$rule_dir/$scratch_rule.csv" ]; then
    echo "the rule failed to run (exit $rule_code); see $rule_dir/run.log" >&2
    return 2
  fi
  return "$rule_code"
}

run_case() {
  name="$1"
  rule="$2"
  args="$3"
  pattern="$4"
  report="$out_dir/self-test-$name"
  mkdir -p "$report/unpatched"
  cp "$out_dir/preservation-before.json" "$report/" 2>/dev/null || true
  prepare_scratch_copy

  run_rule_in_scratch "$rule" "$args" "$report/unpatched" || [ $? -eq 1 ] || return 2
  [ -f "$report/unpatched/$rule.csv" ] || return 2
  if grep -Eq "$pattern" "$report/unpatched/$rule.csv"; then
    echo "self-test $name: the pattern already matches without the patch; the case proves nothing" >&2
    return 2
  fi

  if ! patch --quiet --strip 0 --directory "$scratch" <"$parity_dir/self_test/$name.patch"; then
    echo "self-test $name: the patch no longer applies; refresh it" >&2
    return 2
  fi

  run_rule_in_scratch "$rule" "$args" "$report"
  code=$?
  [ "$code" -eq 2 ] && return 2

  if [ "$code" -eq 1 ] && grep -Eq "$pattern" "$report/$rule.csv"; then
    echo "self-test $name: caught ($(grep -Ec "$pattern" "$report/$rule.csv") matching differences)"
    return 0
  fi

  echo "self-test $name: MISSED (rule $rule exited $code without a difference matching $pattern)" >&2
  return 1
}

worst=0
echo "$cases" | while IFS='|' read -r name rule args pattern; do
  [ -n "$name" ] || continue
  if [ -n "${SELF_TEST_ONLY:-}" ] && [ "$SELF_TEST_ONLY" != "$name" ]; then continue; fi
  run_case "$name" "$rule" "$args" "$pattern"
  code=$?
  if [ "$code" -gt "$worst" ]; then worst="$code"; fi
  echo "$worst" >"$work_dir/worst"
done

exit "$(cat "$work_dir/worst" 2>/dev/null || echo 2)"
