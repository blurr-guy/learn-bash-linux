#!/usr/bin/env bash
set -euo pipefail
declare -A seen=()
out=()
seen_empty=0
for x in "$@"; do
  if [ -z "$x" ]; then
    if [ "$seen_empty" -eq 0 ]; then seen_empty=1; out+=("$x"); fi
    continue
  fi
  if [ -z "${seen[$x]+x}" ]; then
    seen[$x]=1
    out+=("$x")
  fi
done
for x in "${out[@]}"; do printf '%s\n' "$x"; done
printf 'unique=%d\n' "${#out[@]}"
