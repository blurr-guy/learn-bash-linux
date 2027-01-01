#!/usr/bin/env bash
# Checker for 19-first-script/ex02 — Argument inventory
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "no arguments: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
argc=0

UBL_OUT
)" "no arguments: stdout is exactly as specified"
expect_stderr_empty "no arguments: nothing is written to stderr"

run_answer 'a b' '' '*' 'x;y'
expect_exit 0 "spaces empty glob and literals: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
argc=4
1:a b
2:
3:*
4:x;y

UBL_OUT
)" "spaces empty glob and literals: stdout is exactly as specified"
expect_stderr_empty "spaces empty glob and literals: nothing is written to stderr"

run_answer 'one' 'two' 'three'
expect_exit 0 "three simple arguments: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
argc=3
1:one
2:two
3:three

UBL_OUT
)" "three simple arguments: stdout is exactly as specified"
expect_stderr_empty "three simple arguments: nothing is written to stderr"

finish
