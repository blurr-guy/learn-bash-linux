#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then echo "usage: fd-copy.sh SRC DST" >&2; exit 2; fi
src=$1
dst=$2
if [ ! -f "$src" ] || [ ! -r "$src" ]; then printf 'fd-copy.sh: cannot read: %s\n' "$src" >&2; exit 1; fi
dstdir=$(dirname -- "$dst")
if [ -d "$dst" ] || [ ! -d "$dstdir" ] || [ ! -w "$dstdir" ]; then printf 'fd-copy.sh: cannot write: %s\n' "$dst" >&2; exit 1; fi
exec 3< "$src"
exec 4> "$dst"
cat <&3 >&4
exec 3<&-
exec 4>&-
bytes=$(wc -c < "$dst" | tr -d ' ')
printf 'copied=%d\n' "$bytes"
