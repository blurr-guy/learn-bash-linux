#!/usr/bin/env bash
# Exercise 05 — Date translator (reference solution)
set -euo pipefail

echo "weekday: $(date -u -d '2026-12-19' '+%A')"
echo "day-of-year: $(date -u -d '2026-12-19' '+%j')"
echo "epoch: $(date -u -d '2026-12-19 00:00:00 UTC' '+%s')"
echo "iso-week: $(date -u -d '2026-12-19' '+%G-W%V')"
