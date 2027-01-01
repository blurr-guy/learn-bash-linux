#!/usr/bin/env bash
# Exercise 02 — Exclude the cache and compress with bzip2 (reference solution)
set -euo pipefail

tar -cjf clean.tar.bz2 --exclude='cache' backup-src
count="$(tar -tjf clean.tar.bz2 | grep -cv '/$')"
printf 'FILES=%s\n' "$count"
