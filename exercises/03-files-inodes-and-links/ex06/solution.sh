#!/usr/bin/env bash
# Exercise 06 — Link and inode audit (reference solution)
set -euo pipefail
export LC_ALL=C

if [ "$#" -ne 1 ] || [ ! -d "$1" ]; then
  echo "usage: audit.sh DIR" >&2
  exit 2
fi
dir="${1%/}"
[ -n "$dir" ] || dir="/"

broken=$(mktemp)
hard=$(mktemp)
trap 'rm -f -- "$broken" "$hard"' EXIT

while IFS= read -r -d '' link; do
  if [ ! -e "$link" ]; then
    printf '%s\n' "$link" >> "$broken"
  fi
done < <(find "$dir" -type l -print0)

while IFS= read -r -d '' f; do
  printf '%s nlink=%s\n' "$f" "$(stat -c '%h' "$f")" >> "$hard"
done < <(find "$dir" -type f -links +1 -print0)

echo "BROKEN SYMLINKS"
if [ -s "$broken" ]; then LC_ALL=C sort "$broken"; else echo "(none)"; fi
echo
echo "HARD LINKS (nlink>=2)"
if [ -s "$hard" ]; then LC_ALL=C sort "$hard"; else echo "(none)"; fi
