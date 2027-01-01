#!/usr/bin/env bash
# Exercise 04 — Copy awkward names safely (reference solution)
set -euo pipefail

mkdir -p found
find names -type f -name '* *' -print0 | xargs -0 -r -I{} cp -- {} found/
printf 'copied=%s\n' "$(find found -type f | wc -l)"
