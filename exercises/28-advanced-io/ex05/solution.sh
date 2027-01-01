#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then echo "usage: sorted-same.sh FILE1 FILE2" >&2; exit 2; fi
for f in "$1" "$2"; do
  if [ ! -f "$f" ] || [ ! -r "$f" ]; then printf 'sorted-same.sh: cannot read: %s\n' "$f" >&2; exit 1; fi
done
f1=$1
f2=$2
if diff -q <(LC_ALL=C sort -u -- "$f1") <(LC_ALL=C sort -u -- "$f2") >/dev/null; then
  echo same
  exit 0
else
  echo different
  exit 1
fi
