#!/usr/bin/env bash
# Checker for 11-awk-text-processing/ex06 — Payroll report with a quarantine file
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 7 "output has five department lines, TOTAL and TOP"
expect_stdout_matches_expected "department report, TOTAL and TOP match the valid employee rows"
expect_file_exists "rejects.txt" "the script creates rejects.txt"
expect_file_eq "rejects.txt" $'2,"Doe, Jane",Marketing,58000,2020-11-03\n7,"Singh, Ankit",Engineering,75000,2017-05-30\n13,"D\'Souza, Maria",HR,49000,2020-10-22' "rejects.txt holds the three shifted rows verbatim, in input order"
finish
