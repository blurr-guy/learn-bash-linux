#!/usr/bin/env bash
# Exercise 04 — Copy awkward names safely
#
# Copy every regular file under names/ whose basename contains a space
# into the directory found/ (flat, same names, same contents).
# Use find ... -print0 with xargs -0 so names with spaces survive.
# Print exactly:
#   copied=6
#
# Try it yourself, then grade it from the lab folder:
#   ./check 08-finding-and-searching/ex04
