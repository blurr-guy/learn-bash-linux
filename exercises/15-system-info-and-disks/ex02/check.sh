#!/usr/bin/env bash
# Checker for 15-system-info-and-disks/ex02 — Filesystem capacity alerts
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '90' <<'UBL_IN'
Filesystem 1024-blocks Used Available Capacity Mounted on
/dev/sda1 100000 70000 30000 70% /
/dev/sdb1 200000 180000 20000 90% /data
/dev/sdc1 50000 49500 500 99% /logs
UBL_IN
expect_exit 0 "two over threshold: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ALERT /data 90%
ALERT /logs 99%
checked=3 alerts=2

UBL_OUT
)" "two over threshold: stdout is exactly as specified"
expect_stderr_empty "two over threshold: nothing is written to stderr"

run_answer '80' <<'UBL_IN'
Filesystem 1024-blocks Used Available Capacity Mounted on
/dev/sda1 100 50 50 50% /
UBL_IN
expect_exit 0 "none over: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
checked=1 alerts=0

UBL_OUT
)" "none over: stdout is exactly as specified"
expect_stderr_empty "none over: nothing is written to stderr"

run_answer '50' < /dev/null
expect_exit 0 "empty: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
checked=0 alerts=0

UBL_OUT
)" "empty: stdout is exactly as specified"
expect_stderr_empty "empty: nothing is written to stderr"

run_answer '101' < /dev/null
expect_exit 2 "bad threshold: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad threshold: stdout is exactly as specified"
expect_stderr_contains 'usage: disk-alert.sh THRESHOLD' "bad threshold: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: disk-alert.sh THRESHOLD' "usage: stderr explains the problem"

finish
