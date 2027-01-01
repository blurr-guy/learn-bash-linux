#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: grade.sh SCORE" >&2; exit 2; fi
raw=$1
if ! [[ $raw =~ ^[0-9]+$ ]]; then printf 'grade.sh: bad score: %s\n' "$raw" >&2; exit 2; fi
n=$((10#$raw))
if [ "$n" -gt 100 ]; then printf 'grade.sh: bad score: %s\n' "$raw" >&2; exit 2; fi
if [ "$n" -ge 90 ]; then echo A
elif [ "$n" -ge 80 ]; then echo B
elif [ "$n" -ge 70 ]; then echo C
elif [ "$n" -ge 60 ]; then echo D
else echo F
fi
