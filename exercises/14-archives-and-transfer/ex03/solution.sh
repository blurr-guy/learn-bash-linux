#!/usr/bin/env bash
# Exercise 03 — Compress the log directory with gzip (reference solution)
set -euo pipefail

gzip fakefs/logs/*.log
for f in fakefs/logs/*.log.gz; do
  lines="$(zcat "$f" | wc -l | tr -d ' ')"
  printf '%s %s\n' "$(basename "$f")" "$lines"
done
