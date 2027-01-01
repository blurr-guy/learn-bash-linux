#!/usr/bin/env bash
# Checker for 08-finding-and-searching/ex02 — Size, depth and permissions
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

export LC_ALL=C

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 10 "output has exactly 10 lines (three headings and seven paths)"
expect_stdout_matches_expected "the report lists the correct big logs, top-level files and executables"
expect_stdout_line 1 "BIG LOGS:" "the report begins with the BIG LOGS: heading"
expect_stdout_line 5 "TOP LEVEL:" "the second section starts with the TOP LEVEL: heading"
expect_stdout_line 7 "EXECUTABLE:" "the third section starts with the EXECUTABLE: heading"
finish
