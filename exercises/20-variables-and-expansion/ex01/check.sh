#!/usr/bin/env bash
# Checker for 20-variables-and-expansion/ex01 — Swap two values
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'alpha' 'beta'
expect_exit 0 "simple swap: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
first=beta
second=alpha

UBL_OUT
)" "simple swap: stdout is exactly as specified"
expect_stderr_empty "simple swap: nothing is written to stderr"

run_answer 'hello world' 'two words'
expect_exit 0 "spaces preserved: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
first=two words
second=hello world

UBL_OUT
)" "spaces preserved: stdout is exactly as specified"
expect_stderr_empty "spaces preserved: nothing is written to stderr"

run_answer '' 'x'
expect_exit 0 "empty value allowed: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
first=x
second=

UBL_OUT
)" "empty value allowed: stdout is exactly as specified"
expect_stderr_empty "empty value allowed: nothing is written to stderr"

run_answer 'only'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: swap.sh A B' "usage: stderr explains the problem"

finish
