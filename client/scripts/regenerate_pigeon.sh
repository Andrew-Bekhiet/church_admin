#!/usr/bin/env bash
# Regenerates the Pigeon host APIs from pigeons/ and formats the Dart output,
# which CI's format check covers.
set -euo pipefail

cd "$(dirname "$0")/.."

run_dart() {
  if command -v fvm >/dev/null 2>&1 && [ -f .fvmrc ]; then
    fvm dart "$@"
  else
    dart "$@"
  fi
}

for input in pigeons/*.dart; do
  run_dart run pigeon --input "$input"
done

run_dart format lib pigeons
