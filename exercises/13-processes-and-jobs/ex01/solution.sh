#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: status-of.sh CODE" >&2; exit 2; fi
case "$1" in ''|*[!0-9]*) echo "usage: status-of.sh CODE" >&2; exit 2 ;; esac
n=$((10#$1))
if [ "$n" -gt 255 ]; then echo "usage: status-of.sh CODE" >&2; exit 2; fi
bash -c "exit $n" || true
printf 'status=%d\n' "$n"
