#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -lt 1 ]; then echo "usage: line-trace.sh SCRIPT [ARG...]" >&2; exit 2; fi
script=$1
shift
if [ ! -f "$script" ] || [ ! -r "$script" ]; then printf 'line-trace.sh: cannot read: %s\n' "$script" >&2; exit 1; fi
cap=$(mktemp)
trap 'rm -f -- "$cap"' EXIT
rc=0
PS4='@${LINENO}: ' bash -x "$script" "$@" 2>"$cap" || rc=$?
printf 'status=%d\n' "$rc"
count=0
while IFS= read -r n; do
  if [ -n "$n" ]; then
    printf 'line %s\n' "$n"
    count=$((count + 1))
  fi
done < <(awk '/^@[0-9]+: / { n=$1; sub(/^@/, "", n); sub(/:$/, "", n); print n }' "$cap" | LC_ALL=C sort -n -u)
printf 'lines=%d\n' "$count"
cat "$cap" >&2
exit "$rc"
