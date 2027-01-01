#!/usr/bin/env bash
set -euo pipefail
declare -A map=()
for pair in "$@"; do
  if [[ $pair != *=* ]]; then printf 'assoc-report.sh: bad pair: %s\n' "$pair" >&2; exit 2; fi
  key=${pair%%=*}
  val=${pair#*=}
  if ! [[ $key =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then printf 'assoc-report.sh: bad pair: %s\n' "$pair" >&2; exit 2; fi
  map["$key"]=$val
done
if [ "${#map[@]}" -eq 0 ]; then echo "count=0"; exit 0; fi
for k in "${!map[@]}"; do printf '%s=%s\n' "$k" "${map[$k]}"; done | LC_ALL=C sort > report.tmp
cat report.tmp
printf 'count=%d\n' "$(wc -l < report.tmp | tr -d ' ')"
rm -f report.tmp
