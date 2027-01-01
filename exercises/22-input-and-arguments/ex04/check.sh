#!/usr/bin/env bash
# Checker for 22-input-and-arguments/ex04 — Greeting tool with getopts
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "default greeting: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
Hello, world!

UBL_OUT
)" "default greeting: stdout is exactly as specified"
expect_stderr_empty "default greeting: nothing is written to stderr"

run_answer '-n' 'Ada Lovelace'
expect_exit 0 "name with spaces: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
Hello, Ada Lovelace!

UBL_OUT
)" "name with spaces: stdout is exactly as specified"
expect_stderr_empty "name with spaces: nothing is written to stderr"

run_answer '-u' '-n' 'ada' '-t' '2'
expect_exit 0 "upper repeated: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
HELLO, ADA!
HELLO, ADA!

UBL_OUT
)" "upper repeated: stdout is exactly as specified"
expect_stderr_empty "upper repeated: nothing is written to stderr"

run_answer '-t' '03' '-n' 'lab'
expect_exit 0 "leading zero count: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
Hello, lab!
Hello, lab!
Hello, lab!

UBL_OUT
)" "leading zero count: stdout is exactly as specified"
expect_stderr_empty "leading zero count: nothing is written to stderr"

run_answer '-h'
expect_exit 0 "help exits zero: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
usage: greet-opts.sh [-u] [-n NAME] [-t COUNT]

UBL_OUT
)" "help exits zero: stdout is exactly as specified"
expect_stderr_empty "help exits zero: nothing is written to stderr"

run_answer '-n'
expect_exit 2 "missing option argument: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing option argument: stdout is exactly as specified"
expect_stderr_contains 'greet-opts.sh: option -n requires an argument' "missing option argument: stderr explains the problem"

run_answer '-t'
expect_exit 2 "missing count argument: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing count argument: stdout is exactly as specified"
expect_stderr_contains 'greet-opts.sh: option -t requires an argument' "missing count argument: stderr explains the problem"

run_answer '-x'
expect_exit 2 "invalid option: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "invalid option: stdout is exactly as specified"
expect_stderr_contains 'greet-opts.sh: invalid option: -x' "invalid option: stderr explains the problem"

run_answer '-u' 'extra'
expect_exit 2 "unexpected operand: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "unexpected operand: stdout is exactly as specified"
expect_stderr_contains 'greet-opts.sh: unexpected argument: extra' "unexpected operand: stderr explains the problem"

run_answer '-t' '0'
expect_exit 2 "count zero: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "count zero: stdout is exactly as specified"
expect_stderr_contains 'greet-opts.sh: bad count: 0' "count zero: stderr explains the problem"

run_answer '-t' '6'
expect_exit 2 "count too large: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "count too large: stdout is exactly as specified"
expect_stderr_contains 'greet-opts.sh: bad count: 6' "count too large: stderr explains the problem"

run_answer '-t' 'two'
expect_exit 2 "count non-numeric: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "count non-numeric: stdout is exactly as specified"
expect_stderr_contains 'greet-opts.sh: bad count: two' "count non-numeric: stderr explains the problem"

finish
