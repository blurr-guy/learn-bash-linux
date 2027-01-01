#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then
  echo "usage: slug.sh TEXT" >&2
  exit 2
fi
s=${1,,}
s=$(printf '%s' "$s" | tr -s '[:space:]_' '-')
while [[ $s == *--* ]]; do
  s=${s//--/-}
done
s=${s#-}
s=${s%-}
printf 'slug=%s\nlength=%d\n' "$s" "${#s}"
