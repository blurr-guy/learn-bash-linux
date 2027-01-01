#!/usr/bin/env bash
# Checker for 25-arrays/ex01 — Reverse and count arguments
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'one' 'two' 'three'
expect_exit 0 "three simple words: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=3
three
two
one

UBL_OUT
)" "three simple words: stdout is exactly as specified"
expect_stderr_empty "three simple words: nothing is written to stderr"

run_answer 'a b' '' 'c'
expect_exit 0 "spaces and empty argument: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=3
c

a b

UBL_OUT
)" "spaces and empty argument: stdout is exactly as specified"
expect_stderr_empty "spaces and empty argument: nothing is written to stderr"

run_answer "$@"
expect_exit 0 "no arguments: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=0

UBL_OUT
)" "no arguments: stdout is exactly as specified"
expect_stderr_empty "no arguments: nothing is written to stderr"

finish
