#!/usr/bin/env bash
# Checker for 03-files-inodes-and-links/ex03 — A file at a glance
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'text/hello.txt'
expect_exit 0 "text file: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
file=text/hello.txt
type=regular
lines=3
head=Hello, World!
tail=Bash is fun.

UBL_OUT
)" "text file: stdout is exactly as specified"
expect_stderr_empty "text file: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '' > empty.txt )
run_answer 'empty.txt'
expect_exit 0 "empty file has no first line: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
file=empty.txt
type=regular
lines=0
head=
tail=

UBL_OUT
)" "empty file has no first line: stdout is exactly as specified"
expect_stderr_empty "empty file has no first line: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && mkdir -p sub )
run_answer 'sub'
expect_exit 0 "directory prints two lines: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
file=sub
type=directory

UBL_OUT
)" "directory prints two lines: stdout is exactly as specified"
expect_stderr_empty "directory prints two lines: nothing is written to stderr"

run_answer 'ghost.txt'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'ghost.txt' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "wrong argument count: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "wrong argument count: stdout is exactly as specified"
expect_stderr_contains 'usage: glance FILE' "wrong argument count: stderr explains the problem"

finish
