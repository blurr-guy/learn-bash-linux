#!/usr/bin/env bash
# Checker for 07-pipes-and-filters/ex01 — Stream counts summary
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@" <<'UBL_IN'
hello world
UBL_IN
expect_exit 0 "one line of two words: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
lines=1 words=2 bytes=12

UBL_OUT
)" "one line of two words: stdout is exactly as specified"
expect_stderr_empty "one line of two words: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
a b
c
UBL_IN
expect_exit 0 "multi-line input: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
lines=2 words=3 bytes=6

UBL_OUT
)" "multi-line input: stdout is exactly as specified"
expect_stderr_empty "multi-line input: nothing is written to stderr"

run_answer "$@" < /dev/null
expect_exit 0 "empty input: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
lines=0 words=0 bytes=0

UBL_OUT
)" "empty input: stdout is exactly as specified"
expect_stderr_empty "empty input: nothing is written to stderr"

finish
