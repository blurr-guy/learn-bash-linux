#!/usr/bin/env bash
# Exercise 06 — Canonical paths (reference solution)
set -euo pipefail

paths=(
  'fakefs/logs/../logs/./app1.log'
  'fakefs//projects///alpha/'
  'fakefs/tmp/cache/../../docs'
)

for p in "${paths[@]}"; do
  abs=$(realpath -m -- "$p")
  rel=$(realpath -m --relative-to=fakefs -- "$p")
  printf '%s -> %s | %s\n' "$p" "$abs" "$rel"
done
