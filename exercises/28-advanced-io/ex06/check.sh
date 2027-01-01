#!/usr/bin/env bash
# Checker for 28-advanced-io/ex06 — Relay a file through a named pipe
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -f relay.out && printf 'one  two\nthree' > in.txt )
run_answer 'in.txt'
expect_exit 0 "text with no final newline: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
bytes=14
lines=1

UBL_OUT
)" "text with no final newline: stdout is exactly as specified"
expect_stderr_empty "text with no final newline: nothing is written to stderr"
expect_file_eq 'relay.out' "$(cat <<'UBL_FILE'
one  two
three
UBL_FILE
)" "text with no final newline: relay.out has the expected content"

( cd "$CHECK_SCRATCH" && rm -f relay.out && printf '' > empty.txt )
run_answer 'empty.txt'
expect_exit 0 "empty file: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
bytes=0
lines=0

UBL_OUT
)" "empty file: stdout is exactly as specified"
expect_stderr_empty "empty file: nothing is written to stderr"
expect_file_eq 'relay.out' "$(cat <<'UBL_FILE'

UBL_FILE
)" "empty file: relay.out has the expected content"

( cd "$CHECK_SCRATCH" && rm -f relay.out && printf 'a\n\n' > blanks.txt )
run_answer 'blanks.txt'
expect_exit 0 "trailing blank lines: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
bytes=3
lines=2

UBL_OUT
)" "trailing blank lines: stdout is exactly as specified"
expect_stderr_empty "trailing blank lines: nothing is written to stderr"

run_answer 'ghost.txt'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'fifo-relay.sh: cannot read: ghost.txt' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: fifo-relay.sh FILE' "usage: stderr explains the problem"

finish
