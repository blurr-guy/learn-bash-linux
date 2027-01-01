#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -lt 2 ]; then
  echo "usage: wrap.sh WIDTH WORD..." >&2
  exit 2
fi
raw=$1
if ! [[ $raw =~ ^[0-9]+$ ]]; then
  printf 'wrap.sh: bad width: %s\n' "$raw" >&2
  exit 2
fi
width=$((10#$raw))
if [ "$width" -lt 5 ] || [ "$width" -gt 40 ]; then
  printf 'wrap.sh: bad width: %s\n' "$raw" >&2
  exit 2
fi
shift
usable=0
for word in "$@"; do
  [ -n "$word" ] && usable=1
done
if [ "$usable" -eq 0 ]; then
  echo "usage: wrap.sh WIDTH WORD..." >&2
  exit 2
fi
line=
for word in "$@"; do
  [ -n "$word" ] || continue
  if [ -z "$line" ]; then
    line=$word
  elif [ $(( ${#line} + 1 + ${#word} )) -le "$width" ]; then
    line="$line $word"
  else
    printf '%s\n' "$line"
    line=$word
  fi
done
printf '%s\n' "$line"
