#!/usr/bin/env bash
# Builds the functions of another commit and of the working tree, and compares
# what the Firebase CLI would deploy of each: names, triggers, regions, options,
# secrets and parameters. Prints the difference and exits 1 when there is one.
# usage: server/firebase/functions/scripts/compare_deployed_functions.sh <commit>   (any cwd, after `npm ci`)
set -euo pipefail

commit=${1:?name the commit to compare with}
functions_dir=$(cd "$(dirname "$0")/.." && pwd)
work_dir=$(mktemp -d "${TMPDIR:-/tmp}/compare-functions.XXXXXX")
trap 'rm -rf "$work_dir"' EXIT

# firebase-functions writes the manifest that `firebase deploy` reads when this variable is set.
write_manifest() {
  local built_dir=$1 manifest=$2

  (cd "$built_dir" && FUNCTIONS_MANIFEST_OUTPUT_PATH="$manifest.raw" node node_modules/firebase-functions/lib/bin/firebase-functions.js)
  node --input-type=module -e '
    import { readFileSync, writeFileSync } from "node:fs";
    const [rawFile, sortedFile] = process.argv.slice(1);
    const byName = ([a], [b]) => (a < b ? -1 : 1);
    const manifest = JSON.parse(readFileSync(rawFile, "utf8"));
    manifest.endpoints = Object.fromEntries(Object.entries(manifest.endpoints).sort(byName));
    manifest.params?.sort((a, b) => byName([a.name], [b.name]));
    manifest.requiredAPIs?.sort((a, b) => byName([a.api], [b.api]));
    writeFileSync(sortedFile, JSON.stringify(manifest, null, 2) + "\n");
  ' "$manifest.raw" "$manifest"
}

mkdir "$work_dir/other"
git -C "$functions_dir" archive "$commit" . | tar -x -C "$work_dir/other"
ln -s "$functions_dir/node_modules" "$work_dir/other/node_modules"

(cd "$work_dir/other" && npm run --silent build)
(cd "$functions_dir" && npm run --silent build)
write_manifest "$work_dir/other" "$work_dir/before.json"
write_manifest "$functions_dir" "$work_dir/after.json"

diff -u "$work_dir/before.json" "$work_dir/after.json"
echo "Same: $(grep -c '"entryPoint"' "$work_dir/after.json") functions, sha256 $(shasum -a 256 "$work_dir/after.json" | cut -c1-16)"
