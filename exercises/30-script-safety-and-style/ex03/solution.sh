#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then echo "usage: idempotent-line.sh FILE LINE" >&2; exit 2; fi
file=$1
line=$2
if [ -z "$line" ]; then echo "usage: idempotent-line.sh FILE LINE" >&2; exit 2; fi
dir=$(dirname -- "$file")
if [ ! -d "$dir" ] || [ -d "$file" ] || { [ -e "$file" ] && [ ! -f "$file" ]; }; then
  printf 'idempotent-line.sh: cannot write: %s\n' "$file" >&2
  exit 1
fi
if [ -f "$file" ] && grep -qxF -e "$line" -- "$file"; then
  echo "action=present"
  exit 0
fi
if [ -f "$file" ] && [ -s "$file" ] && [ -n "$(tail -c 1 -- "$file")" ]; then
  printf '\n%s\n' "$line" >> "$file"
else
  printf '%s\n' "$line" >> "$file"
fi
echo "action=added"
