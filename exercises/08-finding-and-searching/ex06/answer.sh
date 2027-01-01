#!/usr/bin/env bash
# Exercise 06 — Recursive search tool
#
# Usage: ./answer.sh PATTERN [DIR]
#
# Search DIR (default .) recursively for regular files ending in
# .txt, .md, .log or .sh (case-sensitive), skipping any directory named tmp.
# Print sorted "path:line:text" matches, then "matches=<n>".
# Exit 0 on matches, 1 on no matches, 2 on usage error or missing directory.
# Use find -print0 and xargs -0 so file names with spaces work.
#
# Try it yourself, then grade it from the lab folder:
#   ./check 08-finding-and-searching/ex06
