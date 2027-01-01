#!/usr/bin/env bash
# Checker for 01-unix-shell-and-help/ex05 — Date translator
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 4 "output has exactly four lines"
expect_stdout_matches_expected "the four lines match the expected weekday, day-of-year, epoch and ISO week"
finish
