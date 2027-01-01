#!/usr/bin/env bash
# Checker for 12-perl-for-text/ex04 — Count log levels
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@" <<'UBL_IN'
2026-01-01 INFO started
2026-01-01 ERROR failed
2026-01-02 WARN slow
2026-01-02 ERROR again
2026-01-03 INFO ok
UBL_IN
expect_exit 0 "three levels sorted: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ERROR 2
INFO 2
WARN 1

UBL_OUT
)" "three levels sorted: stdout is exactly as specified"
expect_stderr_empty "three levels sorted: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'

not-a-log-line
2026-01-01 INFO good
UBL_IN
expect_exit 0 "malformed and blank lines ignored: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
INFO 1

UBL_OUT
)" "malformed and blank lines ignored: stdout is exactly as specified"
expect_stderr_empty "malformed and blank lines ignored: nothing is written to stderr"

run_answer "$@" < /dev/null
expect_exit 0 "empty input: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty input: stdout is exactly as specified"
expect_stderr_empty "empty input: nothing is written to stderr"

finish
