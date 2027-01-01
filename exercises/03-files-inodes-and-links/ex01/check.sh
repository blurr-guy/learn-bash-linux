#!/usr/bin/env bash
# Checker for 03-files-inodes-and-links/ex01 — Sizes and names from the inode
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'text/hello.txt' 'text/report.txt'
expect_exit 0 "two text fixtures: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
text/hello.txt 45 bytes mode=644
text/report.txt 212 bytes mode=644

UBL_OUT
)" "two text fixtures: stdout is exactly as specified"
expect_stderr_empty "two text fixtures: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && mkdir -p sub && chmod 755 sub )
run_answer 'sub' 'text/hello.txt'
expect_exit 0 "a subdirectory and a file: exits with status 0"
expect_stdout_contains 'sub ' "a subdirectory and a file: stdout mentions sub "
expect_stdout_contains ' bytes mode=755' "a subdirectory and a file: stdout mentions  bytes mode=755"
expect_stdout_contains 'text/hello.txt 45 bytes mode=644' "a subdirectory and a file: stdout mentions text/hello.txt 45 bytes mode=644"
expect_stdout_lines 2 "a subdirectory and a file: output has 2 line(s)"
expect_stderr_empty "a subdirectory and a file: nothing is written to stderr"

run_answer 'text/hello.txt' 'nope.txt' 'text/report.txt'
expect_exit 1 "missing file continues: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
text/hello.txt 45 bytes mode=644
text/report.txt 212 bytes mode=644

UBL_OUT
)" "missing file continues: stdout is exactly as specified"
expect_stderr_contains 'nope.txt' "missing file continues: stderr explains the problem"

run_answer "$@"
expect_exit 2 "no arguments: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "no arguments: stdout is exactly as specified"
expect_stderr_contains 'usage: sizes FILE...' "no arguments: stderr explains the problem"

finish
