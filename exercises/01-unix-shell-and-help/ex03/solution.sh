#!/usr/bin/env bash
# Exercise 03 — What weekday was that? (reference solution)
set -euo pipefail

echo "2027-08-15: $(date -u -d '2027-08-15' '+%A')"
echo "2027-01-26: $(date -u -d '2027-01-26' '+%A')"
echo "2030-01-01: $(date -u -d '2030-01-01' '+%A')"
