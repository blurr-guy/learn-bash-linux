#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then echo "usage: collect-txt.sh SRC DST" >&2; exit 2; fi
src=$1
dst=$2
if [ ! -d "$src" ]; then printf 'collect-txt.sh: not a directory: %s\n' "$src" >&2; exit 1; fi
if [ -e "$dst" ] && [ ! -d "$dst" ]; then printf 'collect-txt.sh: not a directory: %s\n' "$dst" >&2; exit 1; fi
mkdir -p -- "$dst"
count=0
while IFS= read -r -d '' f; do
  rel=${f#"$src"/}
  mkdir -p -- "$(dirname -- "$dst/$rel")"
  cp -p -- "$f" "$dst/$rel"
  printf 'copied %s\n' "$rel"
  count=$((count + 1))
done < <(find "$src" -type f -name '*.txt' -print0 | LC_ALL=C sort -z)
printf 'count=%d\n' "$count"
