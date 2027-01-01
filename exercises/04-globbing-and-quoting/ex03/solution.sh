#!/usr/bin/env bash
set -euo pipefail
n=0
while IFS= read -r line || [ -n "$line" ]; do
  n=$((n + 1))
  printf '<%s>\n' "$line"
done
printf 'lines=%d\n' "$n"
