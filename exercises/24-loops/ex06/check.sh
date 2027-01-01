#!/usr/bin/env bash
# Checker for 24-loops/ex06 — Collatz sequence length
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '1'
expect_exit 0 "one: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1
steps=0

UBL_OUT
)" "one: stdout is exactly as specified"
expect_stderr_empty "one: nothing is written to stderr"

run_answer '6'
expect_exit 0 "classic six: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
6 3 10 5 16 8 4 2 1
steps=8

UBL_OUT
)" "classic six: stdout is exactly as specified"
expect_stderr_empty "classic six: nothing is written to stderr"

run_answer '0003'
expect_exit 0 "leading zeros: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
3 10 5 16 8 4 2 1
steps=7

UBL_OUT
)" "leading zeros: stdout is exactly as specified"
expect_stderr_empty "leading zeros: nothing is written to stderr"

run_answer '0'
expect_exit 2 "zero rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "zero rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: collatz.sh N' "zero rejected: stderr explains the problem"

run_answer '1000001'
expect_exit 2 "too large: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "too large: stdout is exactly as specified"
expect_stderr_contains 'usage: collatz.sh N' "too large: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: collatz.sh N' "usage: stderr explains the problem"

finish
