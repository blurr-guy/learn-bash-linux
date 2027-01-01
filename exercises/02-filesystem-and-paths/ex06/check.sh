#!/usr/bin/env bash
# Checker for 02-filesystem-and-paths/ex06 — Canonical paths
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 3 "output has exactly three lines"
expect_stdout_line 1 \
  "fakefs/logs/../logs/./app1.log -> $CHECK_SCRATCH/fakefs/logs/app1.log | logs/app1.log" \
  "line 1 canonicalises the first path"
expect_stdout_line 2 \
  "fakefs//projects///alpha/ -> $CHECK_SCRATCH/fakefs/projects/alpha | projects/alpha" \
  "line 2 canonicalises the second path"
expect_stdout_line 3 \
  "fakefs/tmp/cache/../../docs -> $CHECK_SCRATCH/fakefs/docs | docs" \
  "line 3 canonicalises the third path"
finish
