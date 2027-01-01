#!/usr/bin/env bash
# Checker for 02-filesystem-and-paths/ex05 — Path gymnastics
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 6 "output has exactly six lines"
expect_stdout_line 1 "here: $CHECK_SCRATCH" "here is the starting directory"
expect_stdout_line 2 "alpha: $CHECK_SCRATCH/fakefs/projects/alpha" "alpha is fakefs/projects/alpha"
expect_stdout_line 3 "src: $CHECK_SCRATCH/fakefs/projects/alpha/src" "src is fakefs/projects/alpha/src"
expect_stdout_line 4 "archive: $CHECK_SCRATCH/fakefs/docs/archive" "archive is fakefs/docs/archive"
expect_stdout_line 5 "back: $CHECK_SCRATCH/fakefs/projects/alpha/src" "back is src again after cd -"
expect_stdout_line 6 "top: $CHECK_SCRATCH/fakefs" "top is fakefs"
finish
