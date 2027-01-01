#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then echo "usage: write-atomic.sh FILE TEXT" >&2; exit 2; fi
file=$1
text=$2
dir=$(dirname -- "$file")
if [ ! -d "$dir" ] || [ ! -w "$dir" ]; then printf 'write-atomic.sh: cannot write: %s\n' "$file" >&2; exit 1; fi
tmp=$(mktemp "$dir/.write-atomic.XXXXXX")
trap 'rm -f -- "$tmp"' EXIT
printf '%s\n' "$text" > "$tmp"
mv -f -- "$tmp" "$file"
printf 'wrote=%s\n' "$file"
