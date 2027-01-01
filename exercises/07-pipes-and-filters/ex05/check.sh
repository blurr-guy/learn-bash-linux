#!/usr/bin/env bash
# Checker for 07-pipes-and-filters/ex05 — Common lines of two files
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'beta\nalpha with space\nalpha\nbeta\ngamma\n' > one.txt )
( cd "$CHECK_SCRATCH" && printf 'gamma\nbeta\nalpha with space\ndelta\nbeta\n' > two.txt )
run_answer 'one.txt' 'two.txt'
expect_exit 0 "unique common lines sorted: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
alpha with space
beta
gamma

UBL_OUT
)" "unique common lines sorted: stdout is exactly as specified"
expect_stderr_empty "unique common lines sorted: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'a\nb\n' > d1.txt )
( cd "$CHECK_SCRATCH" && printf 'c\nd\n' > d2.txt )
run_answer 'd1.txt' 'd2.txt'
expect_exit 0 "disjoint files print nothing: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "disjoint files print nothing: stdout is exactly as specified"
expect_stderr_empty "disjoint files print nothing: nothing is written to stderr"

run_answer 'one.txt' 'nope.txt'
expect_exit 1 "missing second file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing second file: stdout is exactly as specified"
expect_stderr_contains 'cannot read: nope.txt' "missing second file: stderr explains the problem"

run_answer 'one.txt'
expect_exit 2 "wrong usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "wrong usage: stdout is exactly as specified"
expect_stderr_contains 'usage: common-lines.sh FILE1 FILE2' "wrong usage: stderr explains the problem"

finish
