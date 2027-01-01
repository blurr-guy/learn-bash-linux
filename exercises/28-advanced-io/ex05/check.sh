#!/usr/bin/env bash
# Checker for 28-advanced-io/ex05 — Compare sorted files via process substitution
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'b\na\nc\na\n' > f1.txt && printf 'c\nb\na\n' > f2.txt )
run_answer 'f1.txt' 'f2.txt'
expect_exit 0 "order and duplicates ignored: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
same

UBL_OUT
)" "order and duplicates ignored: stdout is exactly as specified"
expect_stderr_empty "order and duplicates ignored: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'a\nb\n' > f3.txt && printf 'a\nb\nc\n' > f4.txt )
run_answer 'f3.txt' 'f4.txt'
expect_exit 1 "different sets: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
different

UBL_OUT
)" "different sets: stdout is exactly as specified"
expect_stderr_empty "different sets: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '' > e1.txt && printf '' > e2.txt )
run_answer 'e1.txt' 'e2.txt'
expect_exit 0 "empty files are same: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
same

UBL_OUT
)" "empty files are same: stdout is exactly as specified"
expect_stderr_empty "empty files are same: nothing is written to stderr"

run_answer 'f3.txt' 'ghost.txt'
expect_exit 1 "missing second file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing second file: stdout is exactly as specified"
expect_stderr_contains 'sorted-same.sh: cannot read: ghost.txt' "missing second file: stderr explains the problem"

run_answer 'f3.txt'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: sorted-same.sh FILE1 FILE2' "usage: stderr explains the problem"

finish
