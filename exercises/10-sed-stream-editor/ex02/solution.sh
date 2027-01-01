#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: clean-lines.sh FILE" >&2; exit 2; fi
if [ ! -f "$1" ] || [ ! -r "$1" ]; then printf 'clean-lines.sh: cannot read: %s\n' "$1" >&2; exit 1; fi
sed -e 's/#.*//' -e 's/[[:space:]]*$//' -e '/^$/d' -- "$1"
