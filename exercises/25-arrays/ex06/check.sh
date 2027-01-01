#!/usr/bin/env bash
# Checker for 25-arrays/ex06 — Associative key=value report
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'zeta=1' 'alpha=2' 'zeta=3' 'empty=' 'url=a=b'
expect_exit 0 "sorted and overwritten: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
alpha=2
empty=
url=a=b
zeta=3
count=4

UBL_OUT
)" "sorted and overwritten: stdout is exactly as specified"
expect_stderr_empty "sorted and overwritten: nothing is written to stderr"

run_answer 'LAB_NAME=Unix Bash' 'MODE=fast mode'
expect_exit 0 "values with spaces: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
LAB_NAME=Unix Bash
MODE=fast mode
count=2

UBL_OUT
)" "values with spaces: stdout is exactly as specified"
expect_stderr_empty "values with spaces: nothing is written to stderr"

run_answer "$@"
expect_exit 0 "no pairs: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=0

UBL_OUT
)" "no pairs: stdout is exactly as specified"
expect_stderr_empty "no pairs: nothing is written to stderr"

run_answer 'good=1' 'noequals'
expect_exit 2 "missing equals: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing equals: stdout is exactly as specified"
expect_stderr_contains 'assoc-report.sh: bad pair: noequals' "missing equals: stderr explains the problem"

run_answer '1BAD=x'
expect_exit 2 "invalid key: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "invalid key: stdout is exactly as specified"
expect_stderr_contains 'assoc-report.sh: bad pair: 1BAD=x' "invalid key: stderr explains the problem"

finish
