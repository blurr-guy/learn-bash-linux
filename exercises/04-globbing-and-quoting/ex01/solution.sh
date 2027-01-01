#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -gt 1 ]; then
  echo "usage: list-txt.sh [DIR]" >&2
  exit 2
fi
dir="${1:-.}"
if [ ! -d "$dir" ]; then
  printf 'list-txt.sh: not a directory: %s\n' "$dir" >&2
  exit 1
fi
shopt -s nullglob
files=("$dir"/*.txt)
if [ "${#files[@]}" -eq 0 ]; then
  echo none
  exit 0
fi
for f in "${files[@]}"; do
  printf '%s\n' "${f##*/}"
done | LC_ALL=C sort
