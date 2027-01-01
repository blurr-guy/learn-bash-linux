#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then echo "usage: which-dir.sh PATHSTRING COMMAND" >&2; exit 2; fi
cmd=$2
if [ -z "$cmd" ] || [[ $cmd == */* ]]; then printf 'which-dir.sh: bad command: %s\n' "$cmd" >&2; exit 2; fi
IFS=: read -r -a entries <<< "$1"
for d in "${entries[@]}"; do
  [ -n "$d" ] || continue
  if [ -f "$d/$cmd" ] && [ -x "$d/$cmd" ]; then
    printf '%s\n' "$d"
    exit 0
  fi
done
printf 'not-found %s\n' "$cmd"
exit 1
