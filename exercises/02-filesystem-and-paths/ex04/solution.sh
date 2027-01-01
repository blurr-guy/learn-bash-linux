#!/usr/bin/env bash
# Exercise 04 — The flag detective (reference solution)
# shellcheck disable=SC2012  # ls flags, not find, are the subject of this exercise
set -euo pipefail
export LC_ALL=C

cd fakefs
echo "largest: $(ls -1S logs | head -n 1)"
echo "smallest: $(ls -1Sr logs | head -n 1)"
echo 'reverse:'
ls -1r logs
echo 'classified:'
ls -1F
echo "count: $(ls -1 logs | wc -l)"
