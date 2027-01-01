#!/usr/bin/env bash
# Checker for 30-script-safety-and-style/ex02 — Atomic backup file
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'hello\n' > notes.txt )
run_answer 'notes.txt'
expect_exit 0 "simple backup: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
backup=notes.txt.bak bytes=6

UBL_OUT
)" "simple backup: stdout is exactly as specified"
expect_stderr_empty "simple backup: nothing is written to stderr"
expect_file_eq 'notes.txt.bak' "$(cat <<'UBL_FILE'
hello

UBL_FILE
)" "simple backup: notes.txt.bak has the expected content"

( cd "$CHECK_SCRATCH" && printf 'old\n' > report.txt.bak && printf 'one two' > report.txt )
run_answer 'report.txt'
expect_exit 0 "replaces existing backup and keeps no trailing newline: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
backup=report.txt.bak bytes=7

UBL_OUT
)" "replaces existing backup and keeps no trailing newline: stdout is exactly as specified"
expect_stderr_empty "replaces existing backup and keeps no trailing newline: nothing is written to stderr"
expect_file_eq 'report.txt.bak' "$(cat <<'UBL_FILE'
one two
UBL_FILE
)" "replaces existing backup and keeps no trailing newline: report.txt.bak has the expected content"
expect_file_eq 'report.txt' "$(cat <<'UBL_FILE'
one two
UBL_FILE
)" "replaces existing backup and keeps no trailing newline: report.txt has the expected content"

( cd "$CHECK_SCRATCH" && mkdir -p sub && printf 'data\n' > 'sub/my file.txt' )
run_answer 'sub/my file.txt'
expect_exit 0 "file in subdirectory: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
backup=sub/my file.txt.bak bytes=5

UBL_OUT
)" "file in subdirectory: stdout is exactly as specified"
expect_stderr_empty "file in subdirectory: nothing is written to stderr"
expect_file_eq 'sub/my file.txt.bak' "$(cat <<'UBL_FILE'
data

UBL_FILE
)" "file in subdirectory: sub/my file.txt.bak has the expected content"

( cd "$CHECK_SCRATCH" && printf '' > empty.txt )
run_answer 'empty.txt'
expect_exit 0 "empty file: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
backup=empty.txt.bak bytes=0

UBL_OUT
)" "empty file: stdout is exactly as specified"
expect_stderr_empty "empty file: nothing is written to stderr"
expect_file_eq 'empty.txt.bak' "$(cat <<'UBL_FILE'

UBL_FILE
)" "empty file: empty.txt.bak has the expected content"

run_answer 'ghost.txt'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'backup-file.sh: cannot read: ghost.txt' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: backup-file.sh FILE' "usage: stderr explains the problem"

finish
