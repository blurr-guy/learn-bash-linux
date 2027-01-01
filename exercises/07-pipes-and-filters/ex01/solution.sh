#!/usr/bin/env bash
set -euo pipefail
wc | awk '{ printf "lines=%d words=%d bytes=%d\n", $1, $2, $3 }'
