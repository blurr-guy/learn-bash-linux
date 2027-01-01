#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -lt 2 ]; then echo "usage: retry.sh MAX COMMAND..." >&2; exit 2; fi
max=$1
case "$max" in ''|*[!0-9]*) echo "usage: retry.sh MAX COMMAND..." >&2; exit 2 ;; esac
max=$((10#$max))
if [ "$max" -lt 1 ] || [ "$max" -gt 20 ]; then echo "usage: retry.sh MAX COMMAND..." >&2; exit 2; fi
shift
last=0
for ((i = 1; i <= max; i++)); do
  if "$@"; then
    echo "ok attempt=$i"
    exit 0
  else
    last=$?
    echo "attempt=$i failed status=$last"
  fi
done
echo "gave-up attempts=$max"
exit "$last"
