#!/usr/bin/env bash
# Checker for 11-awk-text-processing/ex05 — Data-quality audit of employees.csv
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 5 "output has exactly five audit lines"
expect_stdout_matches_expected "row counts, payroll and average match the audit of employees.csv"
finish
