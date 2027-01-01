#!/usr/bin/env bash
# Checker for 20-variables-and-expansion/ex04 — Integer calculator
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'add' '007' '-3'
expect_exit 0 "add negative and leading zeros: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
4

UBL_OUT
)" "add negative and leading zeros: stdout is exactly as specified"
expect_stderr_empty "add negative and leading zeros: nothing is written to stderr"

run_answer 'mul' '-4' '6'
expect_exit 0 "subtract and multiply: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
-24

UBL_OUT
)" "subtract and multiply: stdout is exactly as specified"
expect_stderr_empty "subtract and multiply: nothing is written to stderr"

run_answer 'div' '-7' '2'
expect_exit 0 "division truncates toward zero: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
-3

UBL_OUT
)" "division truncates toward zero: stdout is exactly as specified"
expect_stderr_empty "division truncates toward zero: nothing is written to stderr"

run_answer 'mod' '17' '5'
expect_exit 0 "modulo: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
2

UBL_OUT
)" "modulo: stdout is exactly as specified"
expect_stderr_empty "modulo: nothing is written to stderr"

run_answer 'pow' '2' '10'
expect_exit 0 "power: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1024

UBL_OUT
)" "power: stdout is exactly as specified"
expect_stderr_empty "power: nothing is written to stderr"

run_answer 'div' '5' '0'
expect_exit 3 "divide by zero: exits with status 3"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "divide by zero: stdout is exactly as specified"
expect_stderr_contains 'error: division by zero' "divide by zero: stderr explains the problem"

run_answer 'mod' '5' '0'
expect_exit 3 "modulo by zero: exits with status 3"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "modulo by zero: stdout is exactly as specified"
expect_stderr_contains 'error: division by zero' "modulo by zero: stderr explains the problem"

run_answer 'pow' '2' '-1'
expect_exit 2 "negative exponent: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "negative exponent: stdout is exactly as specified"
expect_stderr_contains 'calc.sh: bad exponent: -1' "negative exponent: stderr explains the problem"

run_answer 'add' 'x' '1'
expect_exit 2 "bad operand: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad operand: stdout is exactly as specified"
expect_stderr_contains 'calc.sh: bad number: x' "bad operand: stderr explains the problem"

run_answer 'root' '4' '2'
expect_exit 2 "unknown operation: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "unknown operation: stdout is exactly as specified"
expect_stderr_contains 'calc.sh: unknown op: root' "unknown operation: stderr explains the problem"

run_answer 'add' '1'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: calc.sh OP A B' "usage: stderr explains the problem"

finish
