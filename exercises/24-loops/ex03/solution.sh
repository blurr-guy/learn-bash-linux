#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: table.sh N" >&2; exit 2; fi
if ! [[ $1 =~ ^[0-9]+$ ]]; then echo "usage: table.sh N" >&2; exit 2; fi
n=$((10#$1))
if [ "$n" -lt 1 ] || [ "$n" -gt 12 ]; then echo "usage: table.sh N" >&2; exit 2; fi
for ((i = 1; i <= n; i++)); do printf '%d x %d = %d\n' "$i" "$n" $((i * n)); done
