#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then
  echo "usage: common-lines.sh FILE1 FILE2" >&2
  exit 2
fi
for f in "$1" "$2"; do
  if [ ! -f "$f" ] || [ ! -r "$f" ]; then
    printf 'common-lines.sh: cannot read: %s\n' "$f" >&2
    exit 1
  fi
done
export LC_ALL=C
comm -12 <(sort -u -- "$1") <(sort -u -- "$2")
