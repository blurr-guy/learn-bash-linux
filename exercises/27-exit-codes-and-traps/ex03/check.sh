#!/usr/bin/env bash
# Checker for 27-exit-codes-and-traps/ex03 — Atomic write with cleanup trap
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'result.txt' 'hello bash lab'
expect_exit 0 "writes content with spaces: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
wrote=result.txt

UBL_OUT
)" "writes content with spaces: stdout is exactly as specified"
expect_stderr_empty "writes content with spaces: nothing is written to stderr"
expect_file_eq 'result.txt' "$(cat <<'UBL_FILE'
hello bash lab

UBL_FILE
)" "writes content with spaces: result.txt has the expected content"

( cd "$CHECK_SCRATCH" && printf 'old content\n' > data.txt )
run_answer 'data.txt' ''
expect_exit 0 "empty text writes one newline: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
wrote=data.txt

UBL_OUT
)" "empty text writes one newline: stdout is exactly as specified"
expect_stderr_empty "empty text writes one newline: nothing is written to stderr"
expect_file_eq 'data.txt' "$(cat <<'UBL_FILE'


UBL_FILE
)" "empty text writes one newline: data.txt has the expected content"

( cd "$CHECK_SCRATCH" && mkdir -p sub )
run_answer 'sub/new.txt' 'value'
expect_exit 0 "subdirectory: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
wrote=sub/new.txt

UBL_OUT
)" "subdirectory: stdout is exactly as specified"
expect_stderr_empty "subdirectory: nothing is written to stderr"
expect_file_eq 'sub/new.txt' "$(cat <<'UBL_FILE'
value

UBL_FILE
)" "subdirectory: sub/new.txt has the expected content"

run_answer 'nodir/out.txt' 'x'
expect_exit 1 "missing directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing directory: stdout is exactly as specified"
expect_stderr_contains 'write-atomic.sh: cannot write: nodir/out.txt' "missing directory: stderr explains the problem"

run_answer 'only.txt'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: write-atomic.sh FILE TEXT' "usage: stderr explains the problem"

finish
