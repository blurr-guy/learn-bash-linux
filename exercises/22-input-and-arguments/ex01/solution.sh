#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -gt 1 ]; then
  echo "usage: number-lines.sh [FILE]" >&2
  exit 2
fi
if [ "$#" -eq 1 ] && [ "$1" != "-" ]; then
  if [ ! -f "$1" ] || [ ! -r "$1" ]; then
    printf 'number-lines.sh: cannot read: %s\n' "$1" >&2
    exit 1
  fi
fi
n=0
print_line() {
  n=$((n + 1))
  printf '%d: %s\n' "$n" "$1"
}
if [ "$#" -eq 0 ] || [ "$1" = "-" ]; then
  while IFS= read -r line || [ -n "$line" ]; do
    print_line "$line"
  done
else
  while IFS= read -r line || [ -n "$line" ]; do
    print_line "$line"
  done < "$1"
fi
