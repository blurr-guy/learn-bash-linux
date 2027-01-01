#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: fd-count.sh FILE" >&2; exit 2; fi
if [ ! -f "$1" ] || [ ! -r "$1" ]; then printf 'fd-count.sh: cannot read: %s\n' "$1" >&2; exit 1; fi
n=0
exec 3< "$1"
while IFS= read -r line || [ -n "$line" ]; do n=$((n + 1)); done <&3
exec 3<&-
printf 'lines=%d\n' "$n"
