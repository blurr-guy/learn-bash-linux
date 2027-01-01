#!/usr/bin/env bash
# Checker for 15-system-info-and-disks/ex01 — Format an epoch timestamp in UTC
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '0'
expect_exit 0 "epoch zero: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1970-01-01 00:00:00 UTC

UBL_OUT
)" "epoch zero: stdout is exactly as specified"
expect_stderr_empty "epoch zero: nothing is written to stderr"

run_answer '86400'
expect_exit 0 "one day later: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1970-01-02 00:00:00 UTC

UBL_OUT
)" "one day later: stdout is exactly as specified"
expect_stderr_empty "one day later: nothing is written to stderr"

run_answer '1700000000'
expect_exit 0 "modern timestamp: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
2023-11-14 22:13:20 UTC

UBL_OUT
)" "modern timestamp: stdout is exactly as specified"
expect_stderr_empty "modern timestamp: nothing is written to stderr"

run_answer '-5'
expect_exit 2 "negative rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "negative rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: epoch-date.sh EPOCH' "negative rejected: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: epoch-date.sh EPOCH' "usage: stderr explains the problem"

finish
