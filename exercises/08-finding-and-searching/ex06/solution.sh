#!/usr/bin/env bash
# Exercise 06 — Recursive search tool (reference solution)
set -uo pipefail

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
  echo "usage: $0 PATTERN [DIR]" >&2
  exit 2
fi

pattern="$1"
dir="${2:-.}"

if [ ! -d "$dir" ]; then
  echo "not a directory: $dir" >&2
  exit 2
fi

output=$(
  find "$dir" \( -name tmp -type d -prune \) -o \
    \( -type f \( -name '*.txt' -o -name '*.md' -o -name '*.log' -o -name '*.sh' \) -print0 \) 2>/dev/null |
    LC_ALL=C sort -z |
    xargs -0 -r grep -Hn -e "$pattern" -- 2>/dev/null |
    LC_ALL=C sort || true
)

if [ -n "$output" ]; then
  printf '%s\n' "$output"
  count=$(printf '%s\n' "$output" | wc -l)
else
  count=0
fi

echo "matches=$count"

if [ "$count" -gt 0 ]; then
  exit 0
fi
exit 1
