#!/usr/bin/env bash
# Checker for 10-sed-stream-editor/ex05 — Three-way sorted list comparison
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'alpha\nbeta\n\nalpha\ngamma\n' > a.txt )
( cd "$CHECK_SCRATCH" && printf 'beta\ngamma\ndelta\n' > b.txt )
run_answer 'a.txt' 'b.txt'
expect_exit 0 "all three sections: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
only-a
alpha
only-b
delta
both
beta
gamma

UBL_OUT
)" "all three sections: stdout is exactly as specified"
expect_stderr_empty "all three sections: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'x\ny\n' > x1 )
( cd "$CHECK_SCRATCH" && printf 'y\nx\nx\n' > x2 )
run_answer 'x1' 'x2'
expect_exit 0 "identical lists have empty outer sections: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
only-a
only-b
both
x
y

UBL_OUT
)" "identical lists have empty outer sections: stdout is exactly as specified"
expect_stderr_empty "identical lists have empty outer sections: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'a\n' > d1 )
( cd "$CHECK_SCRATCH" && printf 'b\n' > d2 )
run_answer 'd1' 'd2'
expect_exit 0 "disjoint: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
only-a
a
only-b
b
both

UBL_OUT
)" "disjoint: stdout is exactly as specified"
expect_stderr_empty "disjoint: nothing is written to stderr"

run_answer 'a.txt' 'ghost'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'cannot read: ghost' "missing file: stderr explains the problem"

run_answer 'a.txt'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: compare-lists.sh A B' "usage: stderr explains the problem"

finish
