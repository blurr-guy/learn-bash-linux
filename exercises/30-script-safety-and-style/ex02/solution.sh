#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: backup-file.sh FILE" >&2; exit 2; fi
file=$1
if [ ! -f "$file" ] || [ ! -r "$file" ]; then printf 'backup-file.sh: cannot read: %s\n' "$file" >&2; exit 1; fi
dir=$(dirname -- "$file")
tmp=$(mktemp "$dir/.backup.XXXXXX")
trap 'rm -f -- "$tmp"' EXIT
cp -p -- "$file" "$tmp"
mv -f -- "$tmp" "$file.bak"
bytes=$(wc -c < "$file.bak" | tr -d ' ')
printf 'backup=%s.bak bytes=%d\n' "$file" "$bytes"
