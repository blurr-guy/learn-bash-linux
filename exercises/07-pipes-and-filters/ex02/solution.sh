#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
tr -s '[:space:]' '\n' | sed '/^$/d' | sort | uniq -c | sort -k1,1nr -k2,2 | awk '{ print $2, $1 }'
