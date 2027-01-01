#!/usr/bin/env bash
# Checker for 10-sed-stream-editor/ex01 — Lowercase lines with sed
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@" <<'UBL_IN'
Hello, WORLD!
Unix 123
UBL_IN
expect_exit 0 "mixed case: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
hello, world!
unix 123

UBL_OUT
)" "mixed case: stdout is exactly as specified"
expect_stderr_empty "mixed case: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
abc
UBL_IN
expect_exit 0 "already lower: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
abc

UBL_OUT
)" "already lower: stdout is exactly as specified"
expect_stderr_empty "already lower: nothing is written to stderr"

run_answer "$@" < /dev/null
expect_exit 0 "empty: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty: stdout is exactly as specified"
expect_stderr_empty "empty: nothing is written to stderr"

finish
