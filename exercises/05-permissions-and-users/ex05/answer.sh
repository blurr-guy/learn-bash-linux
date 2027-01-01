#!/usr/bin/env bash
# Exercise 05 — Repair insecure permissions
#
# Build the sweep/ tree described in the prompt, then repair regular files:
#   - remove other-write from files selected by find -perm -o+w
#   - remove setuid/setgid from files selected by find -perm /6000
# Leave the sticky bit on sweep/dropbox and the other entries alone.
# Print one line per change in the order required by the prompt.
#
# Grade your work from the lab folder:
#   ./check 05-permissions-and-users/ex05
