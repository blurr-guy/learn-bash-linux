#!/usr/bin/env bash
# Checker for 07-pipes-and-filters/ex03 — Select CSV fields
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '1' '3' <<'UBL_IN'
alice,30,admin
bob,25,dev
UBL_IN
expect_exit 0 "fields one and three: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
alice,admin
bob,dev

UBL_OUT
)" "fields one and three: stdout is exactly as specified"
expect_stderr_empty "fields one and three: nothing is written to stderr"

run_answer '2' <<'UBL_IN'
alice,30,admin
bob,25,dev
UBL_IN
expect_exit 0 "single field: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
30
25

UBL_OUT
)" "single field: stdout is exactly as specified"
expect_stderr_empty "single field: nothing is written to stderr"

run_answer '3' <<'UBL_IN'
a,b
c,d,e
UBL_IN
expect_exit 0 "field beyond the line end is empty: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

e

UBL_OUT
)" "field beyond the line end is empty: stdout is exactly as specified"
expect_stderr_empty "field beyond the line end is empty: nothing is written to stderr"

run_answer '0' <<'UBL_IN'
a,b
UBL_IN
expect_exit 2 "bad field zero: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad field zero: stdout is exactly as specified"
expect_stderr_contains 'bad field: 0' "bad field zero: stderr explains the problem"

run_answer '1' 'x' <<'UBL_IN'
a,b
UBL_IN
expect_exit 2 "bad field letters: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad field letters: stdout is exactly as specified"
expect_stderr_contains 'bad field: x' "bad field letters: stderr explains the problem"

run_answer "$@" <<'UBL_IN'
a,b
UBL_IN
expect_exit 2 "missing fields: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing fields: stdout is exactly as specified"
expect_stderr_contains 'usage: fields.sh FIELD [FIELD...]' "missing fields: stderr explains the problem"

finish
