#!/usr/bin/env bash
# Exercise 03 — A file at a glance (reference solution)
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "usage: glance FILE" >&2
  exit 2
fi

f="$1"
if [ ! -e "$f" ]; then
  printf 'glance: not found: %s\n' "$f" >&2
  exit 1
fi

printf 'file=%s\n' "$f"
if [ -f "$f" ]; then
  echo "type=regular"
  if [ -s "$f" ]; then
    printf 'lines=%s\n' "$(wc -l < "$f" | tr -d ' ')"
    printf 'head=%s\n' "$(head -n 1 -- "$f")"
    printf 'tail=%s\n' "$(tail -n 1 -- "$f")"
  else
    printf 'lines=0\nhead=\ntail=\n'
  fi
elif [ -d "$f" ]; then
  echo "type=directory"
else
  echo "type=other"
fi
