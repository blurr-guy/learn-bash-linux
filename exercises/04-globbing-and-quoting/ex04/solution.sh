#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then
  echo "usage: preview.sh DIR EXT" >&2
  exit 2
fi
dir="$1"
ext="$2"
case "$ext" in
  ''|*/*) printf 'preview.sh: bad extension: %s\n' "$ext" >&2; exit 2 ;;
esac
if [ ! -d "$dir" ]; then
  printf 'preview.sh: not a directory: %s\n' "$dir" >&2
  exit 1
fi
dir="${dir%/}"
[ -n "$dir" ] || dir="/"
shopt -s nullglob
matches=("$dir"/*."$ext")
out=$(mktemp)
trap 'rm -f -- "$out"' EXIT
for f in "${matches[@]}"; do
  [ -f "$f" ] || continue
  printf 'would remove %s\n' "$f" >> "$out"
done
if [ -s "$out" ]; then
  LC_ALL=C sort "$out"
else
  echo "no matches"
fi
