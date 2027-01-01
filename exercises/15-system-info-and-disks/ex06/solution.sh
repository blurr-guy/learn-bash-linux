#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: dir-usage.sh DIR" >&2; exit 2; fi
if [ ! -d "$1" ]; then printf 'dir-usage.sh: not a directory: %s\n' "$1" >&2; exit 2; fi
dir="${1%/}"; [ -n "$dir" ] || dir=/
export LC_ALL=C
tmp=$(mktemp); trap 'rm -f -- "$tmp"' EXIT
while IFS= read -r -d '' d; do
  sz=$(find "$d" -type f -printf '%s\n' | awk '{ s += $1 } END { print s + 0 }')
  name="${d##*/}"
  printf '%s %s\n' "$sz" "$name" >> "$tmp"
done < <(find "$dir" -mindepth 1 -maxdepth 1 -type d -print0)
dirs=$(wc -l < "$tmp" | tr -d ' ')
if [ "$dirs" -eq 0 ]; then echo "total=0 dirs=0"; exit 0; fi
sort -k1,1nr -k2,2 "$tmp"
total=$(awk '{ s += $1 } END { print s + 0 }' "$tmp")
echo "total=$total dirs=$dirs"
