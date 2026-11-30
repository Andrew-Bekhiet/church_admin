#!/usr/bin/env bash
# Regenerates the Pigeon host APIs from pigeons/ and formats the Dart output,
# which CI's format check covers.
set -euo pipefail

cd "$(dirname "$0")/.."

for input in pigeons/*.dart; do
  fvm dart run pigeon --input "$input"
done

fvm dart format lib pigeons
