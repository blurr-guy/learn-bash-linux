#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then echo "usage: compare-lists.sh A B" >&2; exit 2; fi
for f in "$1" "$2"; do
  if [ ! -f "$f" ] || [ ! -r "$f" ]; then printf 'compare-lists.sh: cannot read: %s\n' "$f" >&2; exit 1; fi
done
export LC_ALL=C
sa=$(mktemp); sb=$(mktemp); trap 'rm -f -- "$sa" "$sb"' EXIT
sed '/^$/d' -- "$1" | sort -u > "$sa"
sed '/^$/d' -- "$2" | sort -u > "$sb"
echo only-a; comm -23 "$sa" "$sb"
echo only-b; comm -13 "$sa" "$sb"
echo both; comm -12 "$sa" "$sb"
