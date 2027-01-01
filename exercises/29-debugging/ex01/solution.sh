#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -eq 0 ]; then echo "usage: syntax-check.sh FILE..." >&2; exit 2; fi
for f in "$@"; do
  if [ ! -f "$f" ] || [ ! -r "$f" ]; then printf 'syntax-check.sh: cannot read: %s\n' "$f" >&2; exit 1; fi
done
fail=0
for f in "$@"; do
  if bash -n "$f" 2>/dev/null; then
    printf 'ok %s\n' "$f"
  else
    printf 'fail %s\n' "$f"
    fail=$((fail + 1))
  fi
done
printf 'failed=%d\n' "$fail"
[ "$fail" -eq 0 ]
