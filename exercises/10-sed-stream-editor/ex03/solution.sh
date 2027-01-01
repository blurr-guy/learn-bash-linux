#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 3 ]; then echo "usage: range.sh FILE START END" >&2; exit 2; fi
if [ ! -f "$1" ] || [ ! -r "$1" ]; then printf 'range.sh: cannot read: %s\n' "$1" >&2; exit 1; fi
sed -n "/$2/,/$3/{p; /$3/q;}" -- "$1"
