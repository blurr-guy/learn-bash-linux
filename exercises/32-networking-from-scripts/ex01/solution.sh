#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ] || [ -z "$1" ] || [ -z "$2" ]; then echo "usage: fetch-source.sh SOURCE DEST" >&2; exit 2; fi
source_arg=$1
dest=$2
dir=$(dirname -- "$dest")
if [ ! -d "$dir" ] || [ -d "$dest" ]; then printf 'fetch-source.sh: cannot write: %s\n' "$dest" >&2; exit 1; fi
case $source_arg in
  *://*) url=$source_arg ;;
  *) url="file://$PWD/$source_arg" ;;
esac
tmp=$(mktemp "$dir/.fetch.XXXXXX")
trap 'rm -f -- "$tmp"' EXIT
if ! curl -fsS --connect-timeout 3 --max-time 5 -o "$tmp" "$url" 2>/dev/null; then
  printf 'fetch-source.sh: fetch failed: %s\n' "$source_arg" >&2
  exit 1
fi
bytes=$(wc -c < "$tmp" | tr -d ' ')
mv -f -- "$tmp" "$dest"
printf 'fetched=%s bytes=%d\n' "$dest" "$bytes"
