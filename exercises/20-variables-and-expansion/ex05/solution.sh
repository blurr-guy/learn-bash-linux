#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then
  echo "usage: load-config.sh FILE" >&2
  exit 2
fi
if [ ! -f "$1" ] || [ ! -r "$1" ]; then
  printf 'load-config.sh: cannot read: %s\n' "$1" >&2
  exit 1
fi
trim() {
  local s=$1
  s=${s#"${s%%[![:space:]]*}"}
  s=${s%"${s##*[![:space:]]}"}
  printf '%s' "$s"
}
out=()
n=0
while IFS= read -r line || [ -n "$line" ]; do
  n=$((n + 1))
  if [[ $line =~ ^[[:space:]]*$ ]] || [[ $line =~ ^[[:space:]]*# ]]; then
    continue
  fi
  if [[ $line != *=* ]]; then
    printf 'load-config.sh: bad line %d: %s\n' "$n" "$line" >&2
    exit 1
  fi
  IFS='=' read -r key val <<< "$line"
  key=$(trim "$key")
  val=$(trim "$val")
  if ! [[ $key =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
    printf 'load-config.sh: bad line %d: %s\n' "$n" "$line" >&2
    exit 1
  fi
  out+=("$key=$val")
done < "$1"
for item in "${out[@]}"; do
  printf '%s\n' "$item"
done
printf 'count=%d\n' "${#out[@]}"
