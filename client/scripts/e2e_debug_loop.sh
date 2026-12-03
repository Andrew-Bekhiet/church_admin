#!/usr/bin/env bash
# TEMPORARY (debug/e2e-first-result-hang): runs the two journeys that lose a
# subscription's first result, E2E_DEBUG_ITERATIONS times, keeping each
# iteration's backend log and device log. E2E_DEBUG_CPUS caps Hasura and
# Postgres to that many CPUs. Never merge.
# Usage: E2E_DEBUG_OUT=dir [E2E_DEBUG_ITERATIONS=5] [E2E_DEBUG_CPUS=1] scripts/e2e_debug_loop.sh
set -uo pipefail

client_dir="$(cd "$(dirname "$0")/.." && pwd)"
source "$client_dir/scripts/e2e_device.sh"
backend="$client_dir/../server/scripts/e2e-backend.sh"
out="${E2E_DEBUG_OUT:?set E2E_DEBUG_OUT}"
iterations="${E2E_DEBUG_ITERATIONS:-5}"
failed=0

mkdir -p "$out"
e2e_select_device
adb -s "$device" logcat -G 16M || true

for iteration in $(seq 1 "$iterations"); do
  dir="$out/iteration-$iteration"
  mkdir -p "$dir"
  e2e_reset_app
  "$backend" up || { failed=1; continue; }

  if [ -n "${E2E_DEBUG_CPUS:-}" ]; then
    docker update --cpus "$E2E_DEBUG_CPUS" church-admin-e2e-hasura-1 church-admin-e2e-postgres-1 >/dev/null
  fi

  adb -s "$device" logcat -c || true
  e2e_patrol test \
    -t patrol_test/advanced_query_journey_test.dart \
    -t patrol_test/list_sort_journey_test.dart \
    -d "$device" 2>&1 | tee "$dir/patrol.log"
  status=${PIPESTATUS[0]}

  adb -s "$device" logcat -d > "$dir/logcat.txt" 2>&1 || true
  "$backend" logs --no-color > "$dir/backend.log" 2>&1 || true
  echo "iteration $iteration exit $status" | tee -a "$out/summary.txt"
  [ "$status" -eq 0 ] || failed=1
done

exit "$failed"
