#!/usr/bin/env bash
# Checker for 11-awk-text-processing/ex02 — Branch band report from students.csv
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 3 "output has exactly three lines (one per branch)"
expect_stdout_matches_expected "branches appear in CSE, IT, ECE order with correct count and average"
finish
