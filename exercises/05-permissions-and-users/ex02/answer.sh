#!/usr/bin/env bash
# Exercise 02 — Decode a mode string
#
# Your script receives one argument, for example:
#   ./answer.sh -rwxr-xr--
# and must print its three-digit octal mode:
#   754
#
# Ignore the first character (the file type). Score the next nine
# characters in triplets: r = 4, w = 2, x = 1, - = 0.
#
# Grade your work from the lab folder:
#   ./check 05-permissions-and-users/ex02
