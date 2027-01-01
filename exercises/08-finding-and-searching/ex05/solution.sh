#!/usr/bin/env bash
# Exercise 05 — Archive audit with prune, -exec and -delete (reference solution)
set -euo pipefail

echo "EMPTY:"
find fakefs -type d -empty | sort
echo "PROJECT FILES:"
find fakefs/projects -path 'fakefs/projects/alpha/include' -prune -o -type f -print | sort
echo "LOG-BYTES: $(find fakefs/logs -type f -name '*.log' -exec cat {} + | wc -c)"
echo "EXEC:"
find fakefs/scripts -type f -perm -u+x -exec basename {} \; | sort
deleted=$(find fakefs/tmp -type f -name '*.tmp' | wc -l)
find fakefs/tmp -type f -name '*.tmp' -delete
echo "DELETED: $deleted"
