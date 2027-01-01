#!/usr/bin/env bash
# Checker for 38-c-processes-and-signals/ex03 — Signal counter
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'USR1' '1'
expect_exit 0 "one usr1: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
signal=SIGUSR1 handled=1

UBL_OUT
)" "one usr1: stdout is exactly as specified"
expect_stderr_empty "one usr1: nothing is written to stderr"

run_answer 'USR2' '5'
expect_exit 0 "five usr2: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
signal=SIGUSR2 handled=5

UBL_OUT
)" "five usr2: stdout is exactly as specified"
expect_stderr_empty "five usr2: nothing is written to stderr"

run_answer 'USR1' '003'
expect_exit 0 "leading zeros canonical: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
signal=SIGUSR1 handled=3

UBL_OUT
)" "leading zeros canonical: stdout is exactly as specified"
expect_stderr_empty "leading zeros canonical: nothing is written to stderr"

run_answer 'USR2' '1000'
expect_exit 0 "maximum count: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
signal=SIGUSR2 handled=1000

UBL_OUT
)" "maximum count: stdout is exactly as specified"
expect_stderr_empty "maximum count: nothing is written to stderr"

run_answer 'TERM' '1'
expect_exit 2 "term rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "term rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: signal-count.sh USR1|USR2 COUNT' "term rejected: stderr explains the problem"

run_answer 'USR1' '0'
expect_exit 2 "zero count rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "zero count rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: signal-count.sh USR1|USR2 COUNT' "zero count rejected: stderr explains the problem"

run_answer 'USR1' '1001'
expect_exit 2 "too large rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "too large rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: signal-count.sh USR1|USR2 COUNT' "too large rejected: stderr explains the problem"

run_answer 'USR2' 'x'
expect_exit 2 "non numeric rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "non numeric rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: signal-count.sh USR1|USR2 COUNT' "non numeric rejected: stderr explains the problem"

run_answer 'USR1'
expect_exit 2 "missing argument: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing argument: stdout is exactly as specified"
expect_stderr_contains 'usage: signal-count.sh USR1|USR2 COUNT' "missing argument: stderr explains the problem"

finish
