#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: collatz.sh N" >&2; exit 2; fi
if ! [[ $1 =~ ^[0-9]+$ ]]; then echo "usage: collatz.sh N" >&2; exit 2; fi
n=$((10#$1))
if [ "$n" -lt 1 ] || [ "$n" -gt 1000000 ]; then echo "usage: collatz.sh N" >&2; exit 2; fi
steps=0
printf '%d' "$n"
while [ "$n" -gt 1 ]; do
  if (( n % 2 == 0 )); then n=$((n / 2)); else n=$((3 * n + 1)); fi
  steps=$((steps + 1))
  printf ' %d' "$n"
done
printf '\nsteps=%d\n' "$steps"
