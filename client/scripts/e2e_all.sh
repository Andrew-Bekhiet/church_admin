#!/usr/bin/env bash
# Runs every journey in one Patrol invocation: one app build, one device
# reset and one backend start, instead of e2e.sh's per journey. E2eJourney.test
# restores the seeded database and auth accounts before each journey, but on
# iOS the app's state on the simulator (stored preferences, keychain) carries
# over, so a failure that e2e.sh does not reproduce leaked through that state;
# rerun that journey with scripts/e2e.sh. Android clears it between journeys.
# Usage: [E2E_PLATFORM=android|ios] scripts/e2e_all.sh
set -euo pipefail

client_dir="$(cd "$(dirname "$0")/.." && pwd)"
source "$client_dir/scripts/e2e_device.sh"

e2e_select_device
e2e_reset_app
"$client_dir/../server/scripts/e2e-backend.sh" up

targets=()
for journey in "$client_dir"/patrol_test/*_journey_test.dart; do
  targets+=(-t "patrol_test/${journey##*/}")
done

e2e_patrol test "${targets[@]}" -d "$device"
