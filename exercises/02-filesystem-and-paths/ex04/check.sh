#!/usr/bin/env bash
# Checker for 02-filesystem-and-paths/ex04 — The flag detective
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 16 "report has exactly sixteen lines"
expect_stdout_line 1 "largest: error.log" "largest file in logs is error.log"
expect_stdout_line 2 "smallest: run.log" "smallest file in logs is run.log"
expect_stdout_line 5 "error.log" "reverse listing starts run.log, error.log"
expect_stdout_line 9 "README.md" "classified listing starts with README.md"
expect_stdout_line 10 "docs/" "classified listing marks docs/ as a directory"
expect_stdout_matches_expected "the complete report matches the expected output"
finish
