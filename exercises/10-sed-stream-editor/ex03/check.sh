#!/usr/bin/env bash
# Checker for 10-sed-stream-editor/ex03 — Print a regex range
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'head\nBEGIN\nbody one\nEND\ntail\nBEGIN again\n' > log.txt )
run_answer 'log.txt' 'BEGIN' 'END'
expect_exit 0 "inclusive block: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
BEGIN
body one
END

UBL_OUT
)" "inclusive block: stdout is exactly as specified"
expect_stderr_empty "inclusive block: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'alpha\nbeta\n' > no.txt )
run_answer 'no.txt' 'BEGIN' 'END'
expect_exit 0 "no start match: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "no start match: stdout is exactly as specified"
expect_stderr_empty "no start match: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'x\nBEGIN\na\nb\n' > open.txt )
run_answer 'open.txt' 'BEGIN' 'END'
expect_exit 0 "end missing prints to eof: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
BEGIN
a
b

UBL_OUT
)" "end missing prints to eof: stdout is exactly as specified"
expect_stderr_empty "end missing prints to eof: nothing is written to stderr"

run_answer 'nope' 'A' 'B'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'cannot read: nope' "missing file: stderr explains the problem"

run_answer 'log.txt'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: range.sh FILE START END' "usage: stderr explains the problem"

finish
