#!/usr/bin/env bash
# Checker for 15-system-info-and-disks/ex03 — Memory and swap summary from free output
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@" <<'UBL_IN'
              total        used        free      shared  buff/cache   available
Mem: 3936 1200 800 100 1936 2500
Swap: 2047 50 1997
UBL_IN
expect_exit 0 "typical free table: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
mem=1200/3936 swap=50/2047

UBL_OUT
)" "typical free table: stdout is exactly as specified"
expect_stderr_empty "typical free table: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
Mem: 1024 256 768 0 0 768
UBL_IN
expect_exit 0 "no swap line: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
mem=256/1024 swap=0/0

UBL_OUT
)" "no swap line: stdout is exactly as specified"
expect_stderr_empty "no swap line: nothing is written to stderr"

run_answer "$@" < /dev/null
expect_exit 0 "empty input: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
mem=0/0 swap=0/0

UBL_OUT
)" "empty input: stdout is exactly as specified"
expect_stderr_empty "empty input: nothing is written to stderr"

run_answer 'x'
expect_exit 2 "arguments rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "arguments rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: mem-report.sh' "arguments rejected: stderr explains the problem"

finish
