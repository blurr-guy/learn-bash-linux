#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: redact-ips.sh FILE" >&2; exit 2; fi
if [ ! -f "$1" ] || [ ! -r "$1" ]; then printf 'redact-ips.sh: cannot read: %s\n' "$1" >&2; exit 1; fi
sed -E -i.bak 's/([0-9]{1,3}\.){3}[0-9]{1,3}/[redacted]/g' -- "$1"
printf 'redacted %s (backup %s.bak)\n' "$1" "$1"
