#!/usr/bin/env bash
# Sends everything to the Khen Etfi Core in the first sync's order (first-sync),
# or runs the nightly reconciliation by hand (reconcile), under 1000 calls a
# minute. Rerunning either is safe. --dry-run sends and records nothing: for
# first-sync it counts what each step would send, for reconcile it only checks.
# usage: HASURA_SERVER=<graphql url> HASURA_ADMIN_SECRET=<secret> \
#          KHEN_ETFI_CORE_URL=<core base url> KHEN_ETFI_INTEGRATION_KEY=<key> \
#          server/firebase/functions/scripts/khen_etfi_sync.sh first-sync|reconcile [--dry-run]
set -euo pipefail

functions_dir=$(cd "$(dirname "$0")/.." && pwd)

cd "$functions_dir"
npm run --silent build
exec node lib/khen_etfi/khen_etfi_sync_command.js "$@"
