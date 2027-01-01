#!/usr/bin/env bash
# Checker for 19-first-script/ex06 — Word summary with manual option parsing
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'hello' 'bash' 'lab'
expect_exit 0 "plain sentence: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1/1: hello bash lab

UBL_OUT
)" "plain sentence: stdout is exactly as specified"
expect_stderr_empty "plain sentence: nothing is written to stderr"

run_answer '--upper' '-n' '2' 'mix' 'Case'
expect_exit 0 "upper and repeat: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1/2: MIX CASE
2/2: MIX CASE

UBL_OUT
)" "upper and repeat: stdout is exactly as specified"
expect_stderr_empty "upper and repeat: nothing is written to stderr"

run_answer '--count=3' 'go'
expect_exit 0 "equals count form: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1/3: go
2/3: go
3/3: go

UBL_OUT
)" "equals count form: stdout is exactly as specified"
expect_stderr_empty "equals count form: nothing is written to stderr"

run_answer '-u' '--' '-n' 'stays'
expect_exit 0 "double dash protects option-like word: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1/1: -N STAYS

UBL_OUT
)" "double dash protects option-like word: stdout is exactly as specified"
expect_stderr_empty "double dash protects option-like word: nothing is written to stderr"

run_answer '--help'
expect_exit 0 "help on stdout: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
usage: summary.sh [-u|--upper] [-n N|--count N] [--] WORD...

UBL_OUT
)" "help on stdout: stdout is exactly as specified"
expect_stderr_empty "help on stdout: nothing is written to stderr"

run_answer '--bad' 'x'
expect_exit 2 "unknown option: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "unknown option: stdout is exactly as specified"
expect_stderr_contains 'unknown option: --bad' "unknown option: stderr explains the problem"

run_answer '-n' '9' 'x'
expect_exit 2 "bad count: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad count: stdout is exactly as specified"
expect_stderr_contains 'bad count: 9' "bad count: stderr explains the problem"

run_answer '-n'
expect_exit 2 "missing count argument: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing count argument: stdout is exactly as specified"
expect_stderr_contains '--count needs N' "missing count argument: stderr explains the problem"

run_answer '-u'
expect_exit 2 "no words: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "no words: stdout is exactly as specified"
expect_stderr_contains 'usage: summary.sh' "no words: stderr explains the problem"

finish
