#!/usr/bin/env bash
# Regenerates the Pigeon host APIs and fails when they differ from what is committed.
set -euo pipefail

cd "$(dirname "$0")/.."

if [ -n "$(git status --porcelain -- .)" ]; then
  echo 'Commit or stash your changes first: this check rewrites generated files.' >&2
  exit 2
fi

./scripts/regenerate_pigeon.sh

stale=$(git status --porcelain -- .)
if [ -n "$stale" ]; then
  echo "$stale"
  git diff --stat -- .
  echo 'Pigeon output is out of date. Regenerate with: client/scripts/regenerate_pigeon.sh' >&2
  exit 1
fi
