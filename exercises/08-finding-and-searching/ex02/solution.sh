#!/usr/bin/env bash
# Exercise 02 — Size, depth and permissions (reference solution)
set -euo pipefail

echo "BIG LOGS:"
find fakefs -type f -name '*.log' -size +60c | sort
echo "TOP LEVEL:"
find fakefs -maxdepth 1 -type f | sort
echo "EXECUTABLE:"
find fakefs -type f -perm -u+x | sort
