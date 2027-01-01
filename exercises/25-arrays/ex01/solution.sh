#!/usr/bin/env bash
set -euo pipefail
args=("$@")
len=${#args[@]}
printf 'count=%d\n' "$len"
for ((i = len - 1; i >= 0; i--)); do printf '%s\n' "${args[$i]}"; done
