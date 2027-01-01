#!/usr/bin/env bash
# Exercise 05 — When will it run next?
#
# Usage: answer.sh "CRON_EXPR" "YYYY-MM-DD HH:MM"
# Print the next three runs strictly after the reference time, in UTC,
# as "YYYY-MM-DD HH:MM", one per line.
# Support: M H * * *   |   M H * * D (0 and 7 = Sunday)   |   */N * * * *
# For anything else: print a message to stderr and exit non-zero.
#
# Try it yourself, then grade it from the lab folder:
#   ./check 17-scheduling-and-boot/ex05
