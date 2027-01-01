#!/usr/bin/env bash
set -euo pipefail
total=0
for raw in "$@"; do
  if ! [[ $raw =~ ^-?[0-9]+$ ]]; then printf 'sum-ints.sh: bad integer: %s\n' "$raw" >&2; exit 2; fi
  if [[ $raw == -* ]]; then n=$((-10#${raw#-})); else n=$((10#$raw)); fi
  total=$((total + n))
done
printf 'sum=%d\n' "$total"
