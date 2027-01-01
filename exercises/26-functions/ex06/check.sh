#!/usr/bin/env bash
# Checker for 26-functions/ex06 — Tower of Hanoi moves
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '1'
expect_exit 0 "one disk: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
move disk 1 from A to C
moves=1

UBL_OUT
)" "one disk: stdout is exactly as specified"
expect_stderr_empty "one disk: nothing is written to stderr"

run_answer '02'
expect_exit 0 "two disks: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
move disk 1 from A to B
move disk 2 from A to C
move disk 1 from B to C
moves=3

UBL_OUT
)" "two disks: stdout is exactly as specified"
expect_stderr_empty "two disks: nothing is written to stderr"

run_answer '3'
expect_exit 0 "three disks line count: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
move disk 1 from A to C
move disk 2 from A to B
move disk 1 from C to B
move disk 3 from A to C
move disk 1 from B to A
move disk 2 from B to C
move disk 1 from A to C
moves=7

UBL_OUT
)" "three disks line count: stdout is exactly as specified"
expect_stderr_empty "three disks line count: nothing is written to stderr"

run_answer '0'
expect_exit 2 "zero rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "zero rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: hanoi.sh N' "zero rejected: stderr explains the problem"

run_answer '9'
expect_exit 2 "too large: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "too large: stdout is exactly as specified"
expect_stderr_contains 'usage: hanoi.sh N' "too large: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: hanoi.sh N' "usage: stderr explains the problem"

finish
