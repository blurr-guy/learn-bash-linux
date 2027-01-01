#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then echo "usage: find-lines.sh PATTERN FILE" >&2; exit 2; fi
pattern=$1
file=$2
if [ ! -f "$file" ] || [ ! -r "$file" ]; then printf 'find-lines.sh: cannot read: %s\n' "$file" >&2; exit 1; fi
n=0
found=0
while IFS= read -r line || [ -n "$line" ]; do
  n=$((n + 1))
  if [[ $line == *"$pattern"* ]]; then
    printf '%d:%s\n' "$n" "$line"
    found=1
  fi
done < "$file"
[ "$found" -eq 1 ]
