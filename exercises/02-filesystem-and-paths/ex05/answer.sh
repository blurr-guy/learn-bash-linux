#!/usr/bin/env bash
# Exercise 05 — Path gymnastics
#
# Print six labelled absolute paths:
#   here:    the starting directory
#   alpha:   fakefs/projects/alpha
#   src:     fakefs/projects/alpha/src
#   archive: fakefs/docs/archive, using .. from src
#   back:    fakefs/projects/alpha/src again, after cd -
#   top:     fakefs, using ../../.. from src
#
# Try it yourself, then grade it from the lab folder:
#   ./check 02-filesystem-and-paths/ex05
