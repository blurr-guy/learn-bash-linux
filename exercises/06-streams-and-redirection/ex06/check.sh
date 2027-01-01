#!/usr/bin/env bash
# Checker for 06-streams-and-redirection/ex06 — Route log lines by severity
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@" <<'UBL_IN'
INFO start
ERROR: disk full
INFO done
WARN: slow
UBL_IN
expect_exit 0 "mixed severities: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
INFO start
INFO done
WARN: slow
total=4 errors=1

UBL_OUT
)" "mixed severities: stdout is exactly as specified"
expect_stderr_contains 'ERROR: disk full' "mixed severities: stderr explains the problem"

run_answer "$@" <<'UBL_IN'
INFO one
INFO two
UBL_IN
expect_exit 0 "all normal lines have empty stderr: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
INFO one
INFO two
total=2 errors=0

UBL_OUT
)" "all normal lines have empty stderr: stdout is exactly as specified"
expect_stderr_empty "all normal lines have empty stderr: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
ERROR: a
ERROR: b
UBL_IN
expect_exit 0 "all errors: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
total=2 errors=2

UBL_OUT
)" "all errors: stdout is exactly as specified"
expect_stderr_contains 'ERROR: a' "all errors: stderr explains the problem"
expect_stderr_contains 'ERROR: b' "all errors: stderr explains the problem"

run_answer "$@" < /dev/null
expect_exit 0 "empty input: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
total=0 errors=0

UBL_OUT
)" "empty input: stdout is exactly as specified"
expect_stderr_empty "empty input: nothing is written to stderr"

finish
