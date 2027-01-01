#!/usr/bin/env bash
# Checker for 09-regular-expressions/ex02 — Extract long digit runs
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@" <<'UBL_IN'
order 42 id 7 code 10025
UBL_IN
expect_exit 0 "mixed runs: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
42
10025

UBL_OUT
)" "mixed runs: stdout is exactly as specified"
expect_stderr_empty "mixed runs: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
a1b2c3
UBL_IN
expect_exit 0 "single digits skipped: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "single digits skipped: stdout is exactly as specified"
expect_stderr_empty "single digits skipped: nothing is written to stderr"

run_answer "$@" < /dev/null
expect_exit 0 "empty input: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty input: stdout is exactly as specified"
expect_stderr_empty "empty input: nothing is written to stderr"

finish
