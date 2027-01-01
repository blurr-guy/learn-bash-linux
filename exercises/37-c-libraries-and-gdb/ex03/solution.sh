#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ] || [ -z "$1" ]; then echo "usage: object-symbols.sh SRC" >&2; exit 2; fi
src=$1
if [ ! -f "$src" ] || [ ! -r "$src" ]; then
  printf 'object-symbols.sh: cannot read: %s\n' "$src" >&2
  exit 1
fi
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
if ! gcc -std=c11 -Wall -Wextra -Werror -c "$src" -o "$tmp/obj.o" 2>/dev/null; then
  printf 'object-symbols.sh: compile failed: %s\n' "$src" >&2
  exit 1
fi
symbols=$(nm -g --defined-only "$tmp/obj.o" | awk '$2 ~ /^[TDBR]$/ {print $2 " " $3}' | LC_ALL=C sort -k2,2 -k1,1)
count=0
if [ -n "$symbols" ]; then
  count=$(printf '%s\n' "$symbols" | wc -l | tr -d ' ')
  printf '%s\n' "$symbols"
fi
printf 'count=%d\n' "$count"
