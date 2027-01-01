#!/usr/bin/env bash
# Checker for 13-processes-and-jobs/ex05 — Parallel exit-code queue
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf '# lab batch\nalpha 0\nbeta 5\n\ngamma 0\n' > queue.txt )
run_answer 'queue.txt'
expect_exit 0 "serial output with one failure: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
alpha=0 checked=yes
beta=5 checked=yes
gamma=0 checked=yes
total=3 failed=1

UBL_OUT
)" "serial output with one failure: stdout is exactly as specified"
expect_stderr_empty "serial output with one failure: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'one 3\ntwo 9\n' > q2 )
run_answer 'q2'
expect_exit 0 "all fail: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
one=3 checked=yes
two=9 checked=yes
total=2 failed=2

UBL_OUT
)" "all fail: stdout is exactly as specified"
expect_stderr_empty "all fail: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '# only comments\n\n' > q3 )
run_answer 'q3'
expect_exit 0 "empty queue: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
total=0 failed=0

UBL_OUT
)" "empty queue: stdout is exactly as specified"
expect_stderr_empty "empty queue: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'ok 0\nbad code here\n' > q4 )
run_answer 'q4'
expect_exit 1 "malformed line aborts before launch: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "malformed line aborts before launch: stdout is exactly as specified"
expect_stderr_contains 'bad line 2: bad code here' "malformed line aborts before launch: stderr explains the problem"

run_answer 'ghost'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'cannot read: ghost' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: job-queue.sh QUEUE' "usage: stderr explains the problem"

finish
