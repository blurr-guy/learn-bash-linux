#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 0 ]; then echo "usage: signals.sh" >&2; exit 2; fi
for n in 1 2 15; do
  printf '%s\t%s\n' "$n" "$(kill -l "$n")"
done
