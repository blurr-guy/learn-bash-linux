#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: tidy.sh FILE" >&2; exit 2; fi
if [ ! -f "$1" ] || [ ! -r "$1" ]; then printf 'tidy.sh: cannot read: %s\n' "$1" >&2; exit 1; fi
sed -E -i.orig -e 's/^[[:space:]]+//' -e 's/[[:space:]]+$//' -e 's/[[:space:]]+/ /g' -e '/^$/d' -e 's/\bOPEN\b/CLOSED/g' -- "$1"
n=$(wc -l < "$1" | tr -d ' ')
printf 'changed %s lines=%s\n' "$1" "$n"
