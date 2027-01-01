#!/usr/bin/env bash
# Exercise 05 — Zip vs tar.xz: two archives, one tree
#
# Build fakefs.zip and fakefs.tar.xz from fakefs, extract them into from-zip/
# and from-xz/, then print:
#   ZIP_FILES=<regular files in from-zip/fakefs>
#   XZ_FILES=<regular files in from-xz/fakefs>
#   DIFF_LINES=<number of lines printed by diff -r between the two trees>
#
# Try it yourself, then grade it from the lab folder:
#   ./check 14-archives-and-transfer/ex05
