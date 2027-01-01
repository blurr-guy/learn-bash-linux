#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -lt 1 ]; then
  echo "usage: drop.sh N ARG..." >&2
  exit 2
fi
raw=$1
if ! [[ $raw =~ ^[0-9]+$ ]]; then
  printf 'drop.sh: bad N: %s\n' "$raw" >&2
  exit 2
fi
n=$((10#$raw))
shift
if [ "$n" -ge "$#" ]; then
  shift "$#"
else
  shift "$n"
fi
printf 'count=%d\n' "$#"
for a in "$@"; do
  printf '%s\n' "$a"
done
