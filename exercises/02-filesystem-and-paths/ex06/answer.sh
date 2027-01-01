#!/usr/bin/env bash
# Exercise 06 — Canonical paths
#
# For each of these three paths, print:
#   <original> -> <realpath -m> | <realpath -m --relative-to=fakefs>
#
#   fakefs/logs/../logs/./app1.log
#   fakefs//projects///alpha/
#   fakefs/tmp/cache/../../docs
#
# Try it yourself, then grade it from the lab folder:
#   ./check 02-filesystem-and-paths/ex06
