#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 3 ]; then
  echo "usage: rename-ext.sh DIR OLDEXT NEWEXT" >&2
  exit 2
fi
dir="$1"
old="$2"
new="$3"
for ext in "$old" "$new"; do
  case "$ext" in
    ''|*/*) printf 'rename-ext.sh: bad extension: %s\n' "$ext" >&2; exit 2 ;;
  esac
done
if [ ! -d "$dir" ]; then
  printf 'rename-ext.sh: not a directory: %s\n' "$dir" >&2
  exit 1
fi
renamed=0
skipped=0
while IFS= read -r -d '' f; do
  name="${f##*/}"
  if [[ "$name" == *."$old" ]]; then
    dest="${f%."$old"}.$new"
    if [ -e "$dest" ] || [ -L "$dest" ]; then
      printf 'skip %s: %s exists\n' "$f" "$dest" >&2
      skipped=$((skipped + 1))
    else
      mv -- "$f" "$dest"
      printf 'renamed %s -> %s\n' "$f" "$dest"
      renamed=$((renamed + 1))
    fi
  fi
done < <(find "$dir" -type f -print0 | LC_ALL=C sort -z)
printf 'renamed=%d skipped=%d\n' "$renamed" "$skipped"
