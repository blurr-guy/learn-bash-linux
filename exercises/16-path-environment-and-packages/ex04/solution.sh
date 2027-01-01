#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then echo "usage: shadow.sh SEARCHPATH COMMAND" >&2; exit 2; fi
cmd=$2
if [ -z "$cmd" ] || [[ $cmd == */* ]]; then printf 'shadow.sh: bad command: %s\n' "$cmd" >&2; exit 2; fi
IFS=: read -r -a entries <<< "$1"
idx=0 found=0 winner=
for d in "${entries[@]}"; do
  [ -n "$d" ] || continue
  idx=$((idx + 1))
  if [ -f "$d/$cmd" ] && [ -x "$d/$cmd" ]; then
    printf '%d %s/%s\n' "$idx" "$d" "$cmd"
    if [ "$found" -eq 0 ]; then winner=$d; fi
    found=$((found + 1))
  fi
done
if [ "$found" -eq 0 ]; then
  printf 'not-found %s\n' "$cmd"
  exit 1
fi
printf 'winner=%s\n' "$winner"
