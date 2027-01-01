#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: bg-status.sh CODE" >&2; exit 2; fi
case "$1" in ''|*[!0-9]*) echo "usage: bg-status.sh CODE" >&2; exit 2 ;; esac
n=$((10#$1))
if [ "$n" -gt 255 ]; then echo "usage: bg-status.sh CODE" >&2; exit 2; fi
bash -c "exit $n" & pid=$!
if wait "$pid"; then st=0; else st=$?; fi
printf 'background-code=%d\n' "$st"
