#!/usr/bin/env bash
# Checker for 02-filesystem-and-paths/ex01 — Where the shell stands
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 3 "output has exactly three lines"
expect_stdout_line 1 "$CHECK_SCRATCH" "line 1 is the absolute path of the starting directory"
expect_stdout_line 2 "$CHECK_SCRATCH/fakefs/docs" "line 2 is the absolute path of fakefs/docs"
expect_stdout_line 3 "$HOME" "line 3 is your home directory"
finish
