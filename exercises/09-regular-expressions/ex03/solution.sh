#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: valid-users.sh FILE" >&2; exit 2; fi
if [ ! -f "$1" ] || [ ! -r "$1" ]; then printf 'valid-users.sh: cannot read: %s\n' "$1" >&2; exit 1; fi
export LC_ALL=C
grep -xE '[a-z][a-z0-9_]{2,7}' -- "$1" || true
