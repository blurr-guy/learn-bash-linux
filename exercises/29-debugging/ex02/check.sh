#!/usr/bin/env bash
# Checker for 29-debugging/ex02 — CRLF scanner
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'a\r\nb\nc\r\nlast' > mixed.txt )
run_answer 'mixed.txt'
expect_exit 0 "mixed endings and unterminated final line: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
crlf=2
lf=2
total=4

UBL_OUT
)" "mixed endings and unterminated final line: stdout is exactly as specified"
expect_stderr_empty "mixed endings and unterminated final line: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'x\r\ny\r\n' > crlf.txt )
run_answer 'crlf.txt'
expect_exit 0 "only CRLF: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
crlf=2
lf=0
total=2

UBL_OUT
)" "only CRLF: stdout is exactly as specified"
expect_stderr_empty "only CRLF: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'one\ntwo\nthree\n' > lf.txt )
run_answer 'lf.txt'
expect_exit 0 "only LF: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
crlf=0
lf=3
total=3

UBL_OUT
)" "only LF: stdout is exactly as specified"
expect_stderr_empty "only LF: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'a\r\nb\r' > trail.txt )
run_answer 'trail.txt'
expect_exit 0 "unterminated CR final line counts lf: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
crlf=1
lf=1
total=2

UBL_OUT
)" "unterminated CR final line counts lf: stdout is exactly as specified"
expect_stderr_empty "unterminated CR final line counts lf: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '' > empty.txt )
run_answer 'empty.txt'
expect_exit 0 "empty file: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
crlf=0
lf=0
total=0

UBL_OUT
)" "empty file: stdout is exactly as specified"
expect_stderr_empty "empty file: nothing is written to stderr"

run_answer 'ghost.txt'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'crlf-scan.sh: cannot read: ghost.txt' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: crlf-scan.sh FILE' "usage: stderr explains the problem"

finish
