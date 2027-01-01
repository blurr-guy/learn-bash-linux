#!/usr/bin/env bash
# Checker for 02-filesystem-and-paths/ex03 — Relative path workout
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 4 "output has exactly four lines"
expect_stdout_line 1 "start: $CHECK_SCRATCH/fakefs" "start is the absolute path of fakefs"
expect_stdout_line 2 "up: $CHECK_SCRATCH" "up is the parent of fakefs"
expect_stdout_line 3 "back: $CHECK_SCRATCH/fakefs" "back is fakefs again after cd -"
expect_stdout_line 4 "docs: $CHECK_SCRATCH/fakefs/docs" "docs is the absolute path of fakefs/docs"
finish
