#!/usr/bin/env bash
# Exercise 05 — Archive audit with prune, -exec and -delete
#
# Print this report for fakefs/ and remove only fakefs/tmp/**/*.tmp:
#   EMPTY:          sorted empty directories under fakefs
#   PROJECT FILES:  regular files under fakefs/projects, pruning alpha/include
#   LOG-BYTES:      total bytes of fakefs/logs/*.log via find -exec ... +
#   EXEC:           basenames of owner-executable files under fakefs/scripts
#   DELETED:        number of *.tmp files deleted under fakefs/tmp
#
# Try it yourself, then grade it from the lab folder:
#   ./check 08-finding-and-searching/ex05
