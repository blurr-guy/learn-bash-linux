#!/usr/bin/env bash
# Exercise 01 — Read a crontab line by line
#
# Your script receives a crontab file path as $1.
# For every job line (not blank, not a comment), print:
#   minute=<f1> hour=<f2> day=<f3> month=<f4> weekday=<f5> command=<rest of line>
# The command may contain spaces; keep it as one value after "command=".
#
# Try it yourself, then grade it from the lab folder:
#   ./check 17-scheduling-and-boot/ex01
