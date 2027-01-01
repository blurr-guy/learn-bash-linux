#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then echo "usage: largest-files.sh DIR N" >&2; exit 2; fi
case "$2" in ''|*[!0-9]*|0) printf 'largest-files.sh: bad N: %s\n' "$2" >&2; exit 2 ;; esac
if [ ! -d "$1" ]; then printf 'largest-files.sh: not a directory: %s\n' "$1" >&2; exit 2; fi
dir="${1%/}"; [ -n "$dir" ] || dir=/
n=$((10#$2))
export LC_ALL=C
find "$dir" -type f -printf '%s %p\n' | sort -k1,1nr -k2,2 | awk -v n="$n" 'NR <= n { print }'
