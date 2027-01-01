#!/usr/bin/env bash
# Exercise 03 — Log triage report (reference solution)
set -euo pipefail

echo "error-lines=$(grep -rh --include='*.log' '\[ERROR\]' fakefs/logs | wc -l)"
echo "error-files=$(grep -rl --include='*.log' '\[ERROR\]' fakefs/logs | sort)"
echo "non-info=$(grep -vc 'INFO' app.log)"
echo "timeout-lines=$(grep -c 'timeout' app.log)"
echo "first-warn=$(grep -rhm1 '\[WARN\]' fakefs/logs)"
