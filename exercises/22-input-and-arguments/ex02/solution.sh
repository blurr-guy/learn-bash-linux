#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then
  echo "usage: field-sum.sh FILE" >&2
  exit 2
fi
if [ ! -f "$1" ] || [ ! -r "$1" ]; then
  printf 'field-sum.sh: cannot read: %s\n' "$1" >&2
  exit 1
fi
n=0
count=0
total=0
while IFS= read -r line || [ -n "$line" ]; do
  n=$((n + 1))
  if [[ $line =~ ^[[:space:]]*$ ]] || [[ $line =~ ^[[:space:]]*# ]]; then
    continue
  fi
  name='' score='' extra=''
  read -r name score extra <<< "$line"
  if [ -z "$name" ] || [ -z "$score" ] || [ -n "$extra" ] || ! [[ $score =~ ^[0-9]+$ ]]; then
    printf 'field-sum.sh: bad line %d: %s\n' "$n" "$line" >&2
    exit 1
  fi
  printf 'name=%s score=%s\n' "$name" "$score"
  count=$((count + 1))
  total=$((total + 10#$score))
done < "$1"
printf 'count=%d total=%d\n' "$count" "$total"
