#!/usr/bin/env bash
# Checker for 13-processes-and-jobs/ex04 — Process table snapshot report
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'user pid ppid state comm\nroot 1 0 S init\nuser 100 1 S bash\nuser 20 100 S sleep\nuser 3 100 S less\n' > ps.txt )
run_answer 'ps.txt' '100'
expect_exit 0 "process with two children sorted numerically: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
process 100 bash state=S parent=1
children=2
3 less
20 sleep

UBL_OUT
)" "process with two children sorted numerically: stdout is exactly as specified"
expect_stderr_empty "process with two children sorted numerically: nothing is written to stderr"

run_answer 'ps.txt' '20'
expect_exit 0 "leaf process has no children: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
process 20 sleep state=S parent=100
children=0

UBL_OUT
)" "leaf process has no children: stdout is exactly as specified"
expect_stderr_empty "leaf process has no children: nothing is written to stderr"

run_answer 'ps.txt' '999'
expect_exit 1 "missing pid: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
missing 999

UBL_OUT
)" "missing pid: stdout is exactly as specified"
expect_stderr_empty "missing pid: nothing is written to stderr"

run_answer 'ghost' '1'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'cannot read: ghost' "missing file: stderr explains the problem"

run_answer 'ps.txt' 'x'
expect_exit 2 "bad usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad usage: stdout is exactly as specified"
expect_stderr_contains 'usage: proc-report.sh FILE PID' "bad usage: stderr explains the problem"

finish
