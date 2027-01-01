#!/usr/bin/env bash
# Exercise 06 — Safe archive extractor
#
# Usage: bash answer.sh ARCHIVE DEST
# Inspect every member before extracting; refuse absolute paths and members
# containing a '..' component; extract safe archives into DEST and report
# EXTRACTED: <regular-file-count>.
#
# Try it yourself, then grade it from the lab folder:
#   ./check 14-archives-and-transfer/ex06
