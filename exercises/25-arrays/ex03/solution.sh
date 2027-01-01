#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: csv-fields.sh LINE" >&2; exit 2; fi
if [ -z "$1" ]; then echo "count=0"; exit 0; fi
IFS=, read -r -a fields <<< "$1,"
printf 'count=%d\n' "${#fields[@]}"
for i in "${!fields[@]}"; do printf '%d=%s\n' "$((i + 1))" "${fields[$i]}"; done
