#!/usr/bin/env bash
# Checker for 22-input-and-arguments/ex01 — Number lines of a file or stdin
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@" <<'UBL_IN'
first  line
	second\\path

last
UBL_IN
expect_exit 0 "reads stdin with spacing and backslashes: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1: first  line
2: 	second\\path
3: 
4: last

UBL_OUT
)" "reads stdin with spacing and backslashes: stdout is exactly as specified"
expect_stderr_empty "reads stdin with spacing and backslashes: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'alpha\nomega' > input.txt )
run_answer 'input.txt'
expect_exit 0 "file without final newline: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1: alpha
2: omega

UBL_OUT
)" "file without final newline: stdout is exactly as specified"
expect_stderr_empty "file without final newline: nothing is written to stderr"

run_answer '-' <<'UBL_IN'
via stdin
UBL_IN
expect_exit 0 "dash reads stdin: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1: via stdin

UBL_OUT
)" "dash reads stdin: stdout is exactly as specified"
expect_stderr_empty "dash reads stdin: nothing is written to stderr"

run_answer "$@" < /dev/null
expect_exit 0 "empty stdin: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty stdin: stdout is exactly as specified"
expect_stderr_empty "empty stdin: nothing is written to stderr"

run_answer 'ghost.txt'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'number-lines.sh: cannot read: ghost.txt' "missing file: stderr explains the problem"

run_answer 'a' 'b'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: number-lines.sh [FILE]' "usage: stderr explains the problem"

finish
