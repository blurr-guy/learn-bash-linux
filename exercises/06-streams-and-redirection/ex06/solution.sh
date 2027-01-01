#!/usr/bin/env bash
set -euo pipefail
total=0
errors=0
while IFS= read -r line || [ -n "$line" ]; do
  total=$((total + 1))
  case "$line" in
    ERROR:*) printf '%s\n' "$line" >&2; errors=$((errors + 1)) ;;
    *) printf '%s\n' "$line" ;;
  esac
done
printf 'total=%d errors=%d\n' "$total" "$errors"
