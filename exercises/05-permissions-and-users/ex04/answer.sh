#!/usr/bin/env bash
# Exercise 04 — Audit a tree with find -perm
#
# Build the audit/ tree described in the prompt with the exact modes:
#   audit/notes.txt  644      audit/helper  4755
#   audit/open.txt   666      audit/runner  2755
#   audit/secret.txt 600      audit/shared/ 1777
#                             audit/plain/  755
# Then print the sorted matches of:
#   find audit -perm -o+w    under the header "world-writable:"
#   find audit -perm /7000   under the header "special:"
#
# Grade your work from the lab folder:
#   ./check 05-permissions-and-users/ex04
