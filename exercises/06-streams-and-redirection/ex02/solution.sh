#!/usr/bin/env bash
set -euo pipefail
tee copy.txt | awk '{ printf "%d %s\n", NR, $0 }'
