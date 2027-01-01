#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: cube-table.sh N" >&2; exit 2; fi
if ! [[ $1 =~ ^[0-9]+$ ]]; then echo "usage: cube-table.sh N" >&2; exit 2; fi
n=$((10#$1))
if [ "$n" -lt 1 ] || [ "$n" -gt 12 ]; then echo "usage: cube-table.sh N" >&2; exit 2; fi
printf '%s\n' '  i   i^2     i^3'
for ((i = 1; i <= n; i++)); do
  printf '%3d %5d %7d\n' "$i" $((i * i)) $((i * i * i))
done
