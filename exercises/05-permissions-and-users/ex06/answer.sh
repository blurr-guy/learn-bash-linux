#!/usr/bin/env bash
# Exercise 06 — Symbolic chmod calculator
#
# Your script receives a starting three-digit octal mode and a symbolic
# expression, for example:
#   ./answer.sh 640 u+x,g-w,o=r
# and prints the new three-digit octal mode:
#   744
#
# Support u, g, o, a (and an empty who meaning all), the operators +, -
# and =, and the letters r, w, x. Clauses are applied left to right.
#
# Grade your work from the lab folder:
#   ./check 05-permissions-and-users/ex06
