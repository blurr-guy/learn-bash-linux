#!/usr/bin/env bash
# Exercise 01 — Sizes and names from the inode (reference solution)
set -uo pipefail

if [ "$#" -eq 0 ]; then
  echo "usage: sizes FILE..." >&2
  exit 2
fi

rc=0
for f in "$@"; do
  if stat -c '%s' "$f" >/dev/null 2>&1; then
    printf '%s %s bytes mode=%s\n' "$f" "$(stat -c '%s' "$f")" "$(stat -c '%a' "$f")"
  else
    printf 'sizes: no such file: %s\n' "$f" >&2
    rc=1
  fi
done
exit "$rc"
