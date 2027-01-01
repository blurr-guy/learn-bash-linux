#!/usr/bin/env bash
# Checker for 20-variables-and-expansion/ex06 — Shell-quote arguments safely
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'hello' 'two words'
expect_exit 0 "simple and spaced words: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=2
'hello'
'two words'

UBL_OUT
)" "simple and spaced words: stdout is exactly as specified"
expect_stderr_empty "simple and spaced words: nothing is written to stderr"

run_answer 'it'\''s'
expect_exit 0 "embedded single quote: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=1
'it'\''s'

UBL_OUT
)" "embedded single quote: stdout is exactly as specified"
expect_stderr_empty "embedded single quote: nothing is written to stderr"

run_answer '' 'a; rm * ? [x]'
expect_exit 0 "empty and shell metacharacters: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=2
''
'a; rm * ? [x]'

UBL_OUT
)" "empty and shell metacharacters: stdout is exactly as specified"
expect_stderr_empty "empty and shell metacharacters: nothing is written to stderr"

run_answer "$@"
expect_exit 0 "no arguments: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=0

UBL_OUT
)" "no arguments: stdout is exactly as specified"
expect_stderr_empty "no arguments: nothing is written to stderr"

finish
