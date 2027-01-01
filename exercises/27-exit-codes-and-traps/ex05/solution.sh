#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -lt 2 ]; then echo "usage: retry.sh N CMD..." >&2; exit 2; fi
if ! [[ $1 =~ ^[0-9]+$ ]]; then echo "usage: retry.sh N CMD..." >&2; exit 2; fi
n=$((10#$1))
if [ "$n" -lt 1 ] || [ "$n" -gt 5 ]; then echo "usage: retry.sh N CMD..." >&2; exit 2; fi
shift
for ((i = 1; i <= n; i++)); do
  if "$@" >/dev/null 2>&1; then printf 'succeeded=%d\n' "$i"; exit 0; fi
  if [ "$i" -lt "$n" ]; then printf 'attempt %d failed\n' "$i"; fi
done
printf 'failed=%d\n' "$n" >&2
exit 1
