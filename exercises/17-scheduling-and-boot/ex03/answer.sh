#!/usr/bin/env bash
# Exercise 03 — Audit a crontab for trouble
#
# Your script receives a crontab file path as $1.
# For every job line that has a problem, print "<line>: <problem>" using the
# original 1-based line number. Possible problems, checked in this order:
#   too-few-fields | bad-minute | bad-hour | unescaped-percent
# Ignore blank lines, comment lines and NAME=value assignments.
# Print at most one problem per line. A clean file prints nothing.
#
# Try it yourself, then grade it from the lab folder:
#   ./check 17-scheduling-and-boot/ex03
