#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then echo "usage: csv-filter.sh FILE MIN" >&2; exit 2; fi
file=$1
min_raw=$2
if ! [[ $min_raw =~ ^[0-9]+$ ]]; then echo "usage: csv-filter.sh FILE MIN" >&2; exit 2; fi
min=$((10#$min_raw))
if [ "$min" -gt 100 ]; then echo "usage: csv-filter.sh FILE MIN" >&2; exit 2; fi
if [ ! -f "$file" ] || [ ! -r "$file" ]; then printf 'csv-filter.sh: cannot read: %s\n' "$file" >&2; exit 1; fi
awk -v min="$min" '
BEGIN { FS = OFS = "," }
NR == 1 { sub(/\r$/, "", $0); print; next }
{ sub(/\r$/, "", $3); if (($3 + 0) >= min) print }
' "$file"
