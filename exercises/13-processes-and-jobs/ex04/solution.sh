#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then echo "usage: proc-report.sh FILE PID" >&2; exit 2; fi
case "$2" in ''|*[!0-9]*) echo "usage: proc-report.sh FILE PID" >&2; exit 2 ;; esac
if [ ! -f "$1" ] || [ ! -r "$1" ]; then printf 'proc-report.sh: cannot read: %s\n' "$1" >&2; exit 1; fi
target=$(awk -v pid="$2" 'NR > 1 && $2 == pid { print $2, $5, $4, $3; exit }' "$1")
if [ -z "$target" ]; then echo "missing $2"; exit 1; fi
read -r pid comm state ppid <<< "$target"
echo "process $pid $comm state=$state parent=$ppid"
tmp=$(mktemp); trap 'rm -f -- "$tmp"' EXIT
awk -v pid="$2" 'NR > 1 && $3 == pid { print $2, $5 }' "$1" > "$tmp"
n=$(wc -l < "$tmp" | tr -d ' ')
echo "children=$n"
if [ "$n" -gt 0 ]; then LC_ALL=C sort -n "$tmp"; fi
