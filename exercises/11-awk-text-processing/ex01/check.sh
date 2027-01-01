#!/usr/bin/env bash
# Checker for 11-awk-text-processing/ex01 — Total, average and highest
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 3 "output has exactly three lines"
expect_stdout_matches_expected "total, average and highest match the students.txt report"
finish
