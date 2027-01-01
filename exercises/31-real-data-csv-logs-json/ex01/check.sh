#!/usr/bin/env bash
# Checker for 31-real-data-csv-logs-json/ex01 — CSV score summary
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'name,score\nAda,90\nBob,75\nCy,90\n' > scores.csv )
run_answer 'scores.csv'
expect_exit 0 "three rows: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
rows=3
total=255
max=90
avg=85.00

UBL_OUT
)" "three rows: stdout is exactly as specified"
expect_stderr_empty "three rows: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'name,score\r\nAda Lovelace,90\r\nGrace Hopper,80\r\n' > crlf.csv )
run_answer 'crlf.csv'
expect_exit 0 "CRLF and spaces in name: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
rows=2
total=170
max=90
avg=85.00

UBL_OUT
)" "CRLF and spaces in name: stdout is exactly as specified"
expect_stderr_empty "CRLF and spaces in name: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'name,score\nSolo,7\n' > one.csv )
run_answer 'one.csv'
expect_exit 0 "single row rounding: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
rows=1
total=7
max=7
avg=7.00

UBL_OUT
)" "single row rounding: stdout is exactly as specified"
expect_stderr_empty "single row rounding: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'name,score\n' > empty.csv )
run_answer 'empty.csv'
expect_exit 0 "header only: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
rows=0
total=0
max=0
avg=0.00

UBL_OUT
)" "header only: stdout is exactly as specified"
expect_stderr_empty "header only: nothing is written to stderr"

run_answer 'ghost.csv'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'csv-stats.sh: cannot read: ghost.csv' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: csv-stats.sh FILE' "usage: stderr explains the problem"

finish
