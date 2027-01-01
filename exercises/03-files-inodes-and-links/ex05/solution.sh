#!/usr/bin/env bash
# Exercise 05 — Safe cleanup of temporary files (reference solution)
set -euo pipefail

if [ "$#" -eq 1 ]; then
  mode=dry
  dir="$1"
elif [ "$#" -eq 2 ] && [ "$1" = "--apply" ]; then
  mode=apply
  dir="$2"
else
  echo "usage: cleanup.sh [--apply] DIR" >&2
  exit 2
fi

if [ ! -d "$dir" ]; then
  printf 'cleanup.sh: not a directory: %s\n' "$dir" >&2
  exit 1
fi
dir="${dir%/}"
[ -n "$dir" ] || dir="/"

# Directories below the top that contain no file except .tmp files.
would_be_empty() {
  local d="$1" f n=0
  while IFS= read -r -d '' f; do
    n=$((n + 1))
  done < <(find "$d" -mindepth 1 -maxdepth 1 ! -name '*.tmp' -print0)
  [ "$n" -eq 0 ]
}

if [ "$mode" = dry ]; then
  while IFS= read -r -d '' f; do
    printf 'would remove %s\n' "$f"
  done < <(find "$dir" -type f -name '*.tmp' -print0 | sort -z)
  while IFS= read -r -d '' d; do
    if would_be_empty "$d"; then
      printf 'would rmdir %s\n' "$d"
    fi
  done < <(find "$dir" -mindepth 1 -depth -type d -print0 | sort -zr)
else
  while IFS= read -r -d '' f; do
    rm -- "$f"
    printf 'removed %s\n' "$f"
  done < <(find "$dir" -type f -name '*.tmp' -print0 | sort -z)
  while IFS= read -r -d '' d; do
    rmdir -- "$d"
    printf 'rmdir %s\n' "$d"
  done < <(find "$dir" -mindepth 1 -depth -type d -empty -print0 | sort -zr)
fi
