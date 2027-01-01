#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then
  echo "usage: year-dirs.sh BASE YEAR" >&2
  exit 2
fi
base="$1"
year="$2"
case "$year" in
  [0-9][0-9][0-9][0-9]) ;;
  *) printf 'year-dirs.sh: bad year: %s\n' "$year" >&2; exit 2 ;;
esac
for d in "$base/$year-"{01..12}; do
  mkdir -p -- "$d"
  printf '%s\n' "$d"
done
