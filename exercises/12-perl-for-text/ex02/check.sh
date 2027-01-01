#!/usr/bin/env bash
# Checker for 12-perl-for-text/ex02 — Word frequency with a hash
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@" <<'UBL_IN'
beta alpha alpha gamma beta delta
UBL_IN
expect_exit 0 "clear winner and alphabetical tie: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
alpha 2
beta 2
delta 1
gamma 1

UBL_OUT
)" "clear winner and alphabetical tie: stdout is exactly as specified"
expect_stderr_empty "clear winner and alphabetical tie: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
one	two   one
UBL_IN
expect_exit 0 "whitespace runs and tabs: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
one 2
two 1

UBL_OUT
)" "whitespace runs and tabs: stdout is exactly as specified"
expect_stderr_empty "whitespace runs and tabs: nothing is written to stderr"

run_answer "$@" < /dev/null
expect_exit 0 "empty input: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty input: stdout is exactly as specified"
expect_stderr_empty "empty input: nothing is written to stderr"

finish
