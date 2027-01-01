#!/usr/bin/env bash
# Checker for 26-functions/ex01 — Repeat using a function
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'hello lab' '2'
expect_exit 0 "two copies with space: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
hello lab
hello lab

UBL_OUT
)" "two copies with space: stdout is exactly as specified"
expect_stderr_empty "two copies with space: nothing is written to stderr"

run_answer 'again' '03'
expect_exit 0 "leading zero count: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
again
again
again

UBL_OUT
)" "leading zero count: stdout is exactly as specified"
expect_stderr_empty "leading zero count: nothing is written to stderr"

run_answer 'x' '0'
expect_exit 2 "zero rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "zero rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: repeat-fn.sh WORD N' "zero rejected: stderr explains the problem"

run_answer '' '2'
expect_exit 2 "empty word: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty word: stdout is exactly as specified"
expect_stderr_contains 'usage: repeat-fn.sh WORD N' "empty word: stderr explains the problem"

run_answer 'x'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: repeat-fn.sh WORD N' "usage: stderr explains the problem"

finish
