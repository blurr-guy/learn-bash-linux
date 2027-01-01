#!/usr/bin/env bash
# Exercise 03 — umask laboratory
#
# Your script receives a umask as its only argument, for example:
#   ./answer.sh 027
# Apply it, create file.txt and dir, and print their resulting modes:
#   file 640
#   dir 750
#
# Remove any old file.txt and dir before creating them, because umask
# only affects objects created after it is set.
#
# Grade your work from the lab folder:
#   ./check 05-permissions-and-users/ex03
