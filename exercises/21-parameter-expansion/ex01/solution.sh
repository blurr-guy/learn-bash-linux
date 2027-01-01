#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ] || [ -z "$1" ]; then
  echo "usage: path-parts.sh PATH" >&2
  exit 2
fi
p=$1
case $p in
  */*) dir=${p%/*}; [ -n "$dir" ] || dir=/ ;;
  *) dir=. ;;
esac
base=${p##*/}
stem=${base%.*}
printf 'dir=%s\nbase=%s\nstem=%s\n' "$dir" "$base" "$stem"
