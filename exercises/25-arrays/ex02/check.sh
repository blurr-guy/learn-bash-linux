#!/usr/bin/env bash
# Checker for 25-arrays/ex02 — Stable unique filter
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'b' 'a' 'b' 'c' 'a'
expect_exit 0 "duplicates removed keeping order: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
b
a
c
unique=3

UBL_OUT
)" "duplicates removed keeping order: stdout is exactly as specified"
expect_stderr_empty "duplicates removed keeping order: nothing is written to stderr"

run_answer 'a b' '' 'a b' ''
expect_exit 0 "spaces and empty values: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
a b

unique=2

UBL_OUT
)" "spaces and empty values: stdout is exactly as specified"
expect_stderr_empty "spaces and empty values: nothing is written to stderr"

run_answer "$@"
expect_exit 0 "no arguments: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
unique=0

UBL_OUT
)" "no arguments: stdout is exactly as specified"
expect_stderr_empty "no arguments: nothing is written to stderr"

finish
