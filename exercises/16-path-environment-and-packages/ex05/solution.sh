#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: dpkg-report.sh FILE" >&2; exit 2; fi
if [ ! -f "$1" ] || [ ! -r "$1" ]; then printf 'dpkg-report.sh: cannot read: %s\n' "$1" >&2; exit 1; fi
tmp=$(mktemp)
trap 'rm -f -- "$tmp"' EXIT
awk '$1 == "ii" { printf "%s=%s\n", $2, $3 }' < "$1" | LC_ALL=C sort > "$tmp"
cat "$tmp"
printf 'installed=%d\n' "$(wc -l < "$tmp" | tr -d ' ')"
