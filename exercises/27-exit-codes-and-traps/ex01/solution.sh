#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then echo "usage: exit-with.sh N [MESSAGE]" >&2; exit 2; fi
if ! [[ $1 =~ ^[0-9]+$ ]]; then echo "usage: exit-with.sh N [MESSAGE]" >&2; exit 2; fi
n=$((10#$1))
if [ "$n" -gt 255 ]; then echo "usage: exit-with.sh N [MESSAGE]" >&2; exit 2; fi
message=${2:-bye}
printf '%s\n' "$message"
exit "$n"
