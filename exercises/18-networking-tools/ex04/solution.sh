#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then
  echo "usage: resolve-queries.sh HOSTS QUERIES" >&2
  exit 2
fi
declare -A ip=()
while IFS= read -r line || [ -n "$line" ]; do
  line="${line%%#*}"
  read -r -a parts <<< "$line" || true
  [ "${#parts[@]}" -ge 2 ] || continue
  addr="${parts[0]}"
  for ((i = 1; i < ${#parts[@]}; i++)); do
    name="${parts[$i]}"
    [ -n "${ip[$name]+x}" ] || ip[$name]="$addr"
  done
done < "$1"
while IFS= read -r line || [ -n "$line" ]; do
  line="${line%%#*}"
  read -r -a parts <<< "$line" || true
  [ "${#parts[@]}" -ge 1 ] || continue
  q="${parts[0]}"
  if [ -n "${ip[$q]+x}" ]; then
    printf '%s -> %s\n' "$q" "${ip[$q]}"
  else
    printf '%s -> dns\n' "$q"
  fi
done < "$2"
