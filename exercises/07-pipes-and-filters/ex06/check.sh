#!/usr/bin/env bash
# Checker for 07-pipes-and-filters/ex06 — Totals by department from a CSV
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'dept,amount\neng,100\nops,50\neng,20\nsales,50\n' > data.csv )
run_answer 'data.csv'
expect_exit 0 "totals sorted by total then department: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
eng 120
ops 50
sales 50

UBL_OUT
)" "totals sorted by total then department: stdout is exactly as specified"
expect_stderr_empty "totals sorted by total then department: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'dept,amount\n' > header.csv )
run_answer 'header.csv'
expect_exit 0 "header only prints nothing: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "header only prints nothing: stdout is exactly as specified"
expect_stderr_empty "header only prints nothing: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'dept,amount\r\n\n  \neng,5\r\nops,7\r\n' > crlf.csv )
run_answer 'crlf.csv'
expect_exit 0 "blank lines and CRLF tolerated: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ops 7
eng 5

UBL_OUT
)" "blank lines and CRLF tolerated: stdout is exactly as specified"
expect_stderr_empty "blank lines and CRLF tolerated: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'dept,amount\neng,10\nops,ten\n' > bad.csv )
run_answer 'bad.csv'
expect_exit 1 "bad amount exits 1 with no report: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad amount exits 1 with no report: stdout is exactly as specified"
expect_stderr_contains 'bad amount on line 3: ten' "bad amount exits 1 with no report: stderr explains the problem"

run_answer 'ghost.csv'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'cannot read: ghost.csv' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "wrong usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "wrong usage: stdout is exactly as specified"
expect_stderr_contains 'usage: sum-by-group.sh FILE' "wrong usage: stderr explains the problem"

finish
