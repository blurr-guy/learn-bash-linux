#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: fifo-relay.sh FILE" >&2; exit 2; fi
if [ ! -f "$1" ] || [ ! -r "$1" ]; then printf 'fifo-relay.sh: cannot read: %s\n' "$1" >&2; exit 1; fi
src=$1
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
mkfifo "$tmp/p"
cat "$tmp/p" > relay.out &
pid=$!
cat -- "$src" > "$tmp/p"
wait "$pid"
bytes=$(wc -c < relay.out | tr -d ' ')
lines=$(wc -l < relay.out | tr -d ' ')
printf 'bytes=%d\nlines=%d\n' "$bytes" "$lines"
