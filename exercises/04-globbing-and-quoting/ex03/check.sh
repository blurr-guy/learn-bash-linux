#!/usr/bin/env bash
# Checker for 04-globbing-and-quoting/ex03 — Read lines literally in brackets
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@" <<'UBL_IN'
a  b
$HOME *
  leading and trailing  
back\slash "quote" 'single'
UBL_IN
expect_exit 0 "spaces, dollars, globs and backslashes: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
<a  b>
<$HOME *>
<  leading and trailing  >
<back\slash "quote" 'single'>
lines=4

UBL_OUT
)" "spaces, dollars, globs and backslashes: stdout is exactly as specified"
expect_stderr_empty "spaces, dollars, globs and backslashes: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'


x
UBL_IN
expect_exit 0 "empty lines count: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
<>
<>
<x>
lines=3

UBL_OUT
)" "empty lines count: stdout is exactly as specified"
expect_stderr_empty "empty lines count: nothing is written to stderr"

run_answer "$@" < /dev/null
expect_exit 0 "empty input: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
lines=0

UBL_OUT
)" "empty input: stdout is exactly as specified"
expect_stderr_empty "empty input: nothing is written to stderr"

finish
