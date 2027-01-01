#!/usr/bin/env bash
set -euo pipefail
nums=()
for raw in "$@"; do
  if ! [[ $raw =~ ^-?[0-9]+$ ]]; then printf 'array-stats.sh: bad integer: %s\n' "$raw" >&2; exit 2; fi
  if [[ $raw == -* ]]; then nums+=("$((-10#${raw#-}))"); else nums+=("$((10#$raw))"); fi
done
count=${#nums[@]}
if [ "$count" -eq 0 ]; then printf 'count=0\nsum=0\nmin=-\nmax=-\n'; exit 0; fi
sum=0
min=${nums[0]}
max=${nums[0]}
for ((i = 0; i < count; i++)); do
  v=${nums[$i]}
  sum=$((sum + v))
  if [ "$v" -lt "$min" ]; then min=$v; fi
  if [ "$v" -gt "$max" ]; then max=$v; fi
done
printf 'count=%d\nsum=%d\nmin=%d\nmax=%d\n' "$count" "$sum" "$min" "$max"
