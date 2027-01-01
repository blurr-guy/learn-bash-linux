#!/usr/bin/env bash
# Checker for 07-pipes-and-filters/ex02 — Word frequency, most common first
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@" <<'UBL_IN'
red blue red
Green green
UBL_IN
expect_exit 0 "ties sorted by byte order: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
red 2
Green 1
blue 1
green 1

UBL_OUT
)" "ties sorted by byte order: stdout is exactly as specified"
expect_stderr_empty "ties sorted by byte order: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
one	two   one
UBL_IN
expect_exit 0 "tabs and runs of spaces: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
one 2
two 1

UBL_OUT
)" "tabs and runs of spaces: stdout is exactly as specified"
expect_stderr_empty "tabs and runs of spaces: nothing is written to stderr"

run_answer "$@" < /dev/null
expect_exit 0 "empty input: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty input: stdout is exactly as specified"
expect_stderr_empty "empty input: nothing is written to stderr"

finish
