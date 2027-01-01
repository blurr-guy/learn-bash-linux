#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: trace-run.sh SCRIPT" >&2; exit 2; fi
if [ ! -f "$1" ] || [ ! -r "$1" ]; then printf 'trace-run.sh: cannot read: %s\n' "$1" >&2; exit 1; fi
trace=$(mktemp)
trap 'rm -f -- "$trace"' EXIT
rc=0
bash -x "$1" 2>"$trace" || rc=$?
cat "$trace" >&2
printf 'status=%d\n' "$rc"
