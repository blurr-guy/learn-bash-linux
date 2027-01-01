#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: epoch-date.sh EPOCH" >&2; exit 2; fi
case "$1" in ''|*[!0-9]*) echo "usage: epoch-date.sh EPOCH" >&2; exit 2 ;; esac
TZ=UTC date -d "@$((10#$1))" '+%Y-%m-%d %H:%M:%S UTC'
