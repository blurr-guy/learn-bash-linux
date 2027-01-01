#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -lt 1 ]; then echo "usage: traced-run.sh SCRIPT [ARG...]" >&2; exit 2; fi
script=$1
shift
if [ ! -f "$script" ] || [ ! -r "$script" ]; then printf 'traced-run.sh: cannot read: %s\n' "$script" >&2; exit 1; fi
cap=$(mktemp)
trap 'rm -f -- "$cap"' EXIT
rc=0
bash -x "$script" "$@" 2>"$cap" || rc=$?
lines=$(wc -l < "$cap" | tr -d ' ')
printf 'status=%d\ncaptured=%d\n' "$rc" "$lines"
if [ -s "$cap" ]; then cat "$cap" >&2; fi
exit 0
