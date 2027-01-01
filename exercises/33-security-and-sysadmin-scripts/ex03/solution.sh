#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: world-writable.sh DIR" >&2; exit 2; fi
dir=$1
if [ ! -d "$dir" ]; then printf 'world-writable.sh: not a directory: %s\n' "$dir" >&2; exit 1; fi
count=0
while IFS= read -r -d '' f; do
  mode=$(stat -c '%a' -- "$f")
  printf 'ww %s %s\n' "$mode" "$f"
  count=$((count + 1))
done < <(find "$dir" -type f -perm -0002 -print0 | LC_ALL=C sort -z)
printf 'count=%d\n' "$count"
