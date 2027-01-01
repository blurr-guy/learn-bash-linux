#!/usr/bin/env bash
# Checker for 01-unix-shell-and-help/ex01 — Who and where am I?
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 3 "output has exactly three lines"
expect_stdout_line 1 "$(whoami)" "line 1 is your username"
expect_stdout_line_regex 2 '^[0-9]+$' "line 2 is a number (the numeric UID)"
expect_stdout_line 2 "$(id -u)" "line 2 is your numeric user ID"
expect_stdout_line 3 "$(cd "$CHECK_SCRATCH" && pwd)" "line 3 is the absolute path of the current directory"
finish
