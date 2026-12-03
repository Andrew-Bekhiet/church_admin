#!/usr/bin/env bash
# Resets the hermetic backend and the app's state on a dedicated device (see
# e2e_device.sh), then runs a Patrol test on it; with no argument, every
# journey runs in turn, each against a fresh backend.
# Usage: [E2E_PLATFORM=ios|android] scripts/e2e.sh [patrol_test/<file>_test.dart]
set -euo pipefail

client_dir="$(cd "$(dirname "$0")/.." && pwd)"
source "$client_dir/scripts/e2e_device.sh"

e2e_select_device

run_journey() {
  e2e_reset_app
  "$client_dir/../server/scripts/e2e-backend.sh" up
  e2e_patrol test -t "$1" -d "$device"
}

if [ $# -gt 0 ]; then
  run_journey "$1"
  exit
fi

for journey in "$client_dir"/patrol_test/*_journey_test.dart; do
  run_journey "patrol_test/${journey##*/}"
done
