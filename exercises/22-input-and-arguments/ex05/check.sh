#!/usr/bin/env bash
# Checker for 22-input-and-arguments/ex05 — head-like tool with long options
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf '1\n2\n3\n4\n5\n6\n7\n' > seven.txt )
run_answer 'seven.txt'
expect_exit 0 "default first five lines: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1
2
3
4
5

UBL_OUT
)" "default first five lines: stdout is exactly as specified"
expect_stderr_empty "default first five lines: nothing is written to stderr"

run_answer '-s' '-n' '2' <<'UBL_IN'

alpha

beta
gamma
UBL_IN
expect_exit 0 "skip empty and limit two: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
alpha
beta

UBL_OUT
)" "skip empty and limit two: stdout is exactly as specified"
expect_stderr_empty "skip empty and limit two: nothing is written to stderr"

run_answer '--lines=2' '-' <<'UBL_IN'
x
y
z
UBL_IN
expect_exit 0 "long equals form and attached short: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
x
y

UBL_OUT
)" "long equals form and attached short: stdout is exactly as specified"
expect_stderr_empty "long equals form and attached short: nothing is written to stderr"

run_answer '-sn2' <<'UBL_IN'

a

b
c
UBL_IN
expect_exit 0 "cluster with attached number: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
a
b

UBL_OUT
)" "cluster with attached number: stdout is exactly as specified"
expect_stderr_empty "cluster with attached number: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'dash-one\ndash-two\n' > -weird )
run_answer '-n' '1' '--' '-weird'
expect_exit 0 "double dash protects dash filename: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
dash-one

UBL_OUT
)" "double dash protects dash filename: stdout is exactly as specified"
expect_stderr_empty "double dash protects dash filename: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'p\nq' > partial.txt )
run_answer '--lines' '5' 'partial.txt'
expect_exit 0 "final line without newline: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
p
q

UBL_OUT
)" "final line without newline: stdout is exactly as specified"
expect_stderr_empty "final line without newline: nothing is written to stderr"

run_answer '--skip-empty' '--lines' '3' '-' <<'UBL_IN'


a
b
UBL_IN
expect_exit 0 "long skip-empty form: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
a
b

UBL_OUT
)" "long skip-empty form: stdout is exactly as specified"
expect_stderr_empty "long skip-empty form: nothing is written to stderr"

run_answer '--help'
expect_exit 0 "help: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
usage: take-lines.sh [-s] [-n N] [--] [FILE]

UBL_OUT
)" "help: stdout is exactly as specified"
expect_stderr_empty "help: nothing is written to stderr"

run_answer '--lines'
expect_exit 2 "missing lines value: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing lines value: stdout is exactly as specified"
expect_stderr_contains 'take-lines.sh: option --lines requires a value' "missing lines value: stderr explains the problem"

run_answer '-n'
expect_exit 2 "missing short value: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing short value: stdout is exactly as specified"
expect_stderr_contains 'take-lines.sh: option -n requires a value' "missing short value: stderr explains the problem"

run_answer '--bad'
expect_exit 2 "unknown long option: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "unknown long option: stdout is exactly as specified"
expect_stderr_contains 'take-lines.sh: unknown option: --bad' "unknown long option: stderr explains the problem"

run_answer '-n' '0' <<'UBL_IN'
x
UBL_IN
expect_exit 2 "bad N: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad N: stdout is exactly as specified"
expect_stderr_contains 'take-lines.sh: bad N: 0' "bad N: stderr explains the problem"

run_answer '-n' 'abc'
expect_exit 2 "non-numeric N: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "non-numeric N: stdout is exactly as specified"
expect_stderr_contains 'take-lines.sh: bad N: abc' "non-numeric N: stderr explains the problem"

run_answer 'one.txt' 'two.txt'
expect_exit 2 "second operand: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "second operand: stdout is exactly as specified"
expect_stderr_contains 'take-lines.sh: unexpected argument: two.txt' "second operand: stderr explains the problem"

run_answer 'ghost.txt'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'take-lines.sh: cannot read: ghost.txt' "missing file: stderr explains the problem"

finish
