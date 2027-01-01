#!/usr/bin/env bash
# Checker for 22-input-and-arguments/ex06 — Mixed short and long option parser
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "defaults: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
verbose=0
quiet=0
output=out.txt

UBL_OUT
)" "defaults: stdout is exactly as specified"
expect_stderr_empty "defaults: nothing is written to stderr"

run_answer '-v' '--verbose' '-q'
expect_exit 0 "verbose twice and quiet: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
verbose=2
quiet=1
output=out.txt

UBL_OUT
)" "verbose twice and quiet: stdout is exactly as specified"
expect_stderr_empty "verbose twice and quiet: nothing is written to stderr"

run_answer '-vqoFILE' '-Iinc1' 'file1' '-v'
expect_exit 0 "short clusters with attached values: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
verbose=1
quiet=1
output=FILE
include=inc1
arg=file1
arg=-v

UBL_OUT
)" "short clusters with attached values: stdout is exactly as specified"
expect_stderr_empty "short clusters with attached values: nothing is written to stderr"

run_answer '--output' 'first.txt' '--output=final.txt' '--include=inc1' '--include' 'inc 2' '-Iinc3'
expect_exit 0 "mixed long forms and last output wins: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
verbose=0
quiet=0
output=final.txt
include=inc1
include=inc 2
include=inc3

UBL_OUT
)" "mixed long forms and last output wins: stdout is exactly as specified"
expect_stderr_empty "mixed long forms and last output wins: nothing is written to stderr"

run_answer '-vo' 'result.txt' 'data'
expect_exit 0 "cluster value consumes next argument: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
verbose=1
quiet=0
output=result.txt
arg=data

UBL_OUT
)" "cluster value consumes next argument: stdout is exactly as specified"
expect_stderr_empty "cluster value consumes next argument: nothing is written to stderr"

run_answer '--' '-v' '--bad'
expect_exit 0 "double dash ends options: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
verbose=0
quiet=0
output=out.txt
arg=-v
arg=--bad

UBL_OUT
)" "double dash ends options: stdout is exactly as specified"
expect_stderr_empty "double dash ends options: nothing is written to stderr"

run_answer '--help'
expect_exit 0 "help: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
usage: parse-opts.sh [-v]... [-q] [-o FILE] [-I DIR] [--] [ARG...]

UBL_OUT
)" "help: stdout is exactly as specified"
expect_stderr_empty "help: nothing is written to stderr"

run_answer '--bad'
expect_exit 2 "unknown long option: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "unknown long option: stdout is exactly as specified"
expect_stderr_contains 'parse-opts.sh: unknown option: --bad' "unknown long option: stderr explains the problem"

run_answer '-vz'
expect_exit 2 "unknown short option in cluster: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "unknown short option in cluster: stdout is exactly as specified"
expect_stderr_contains 'parse-opts.sh: unknown option: -z' "unknown short option in cluster: stderr explains the problem"

run_answer '-o'
expect_exit 2 "missing short value: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing short value: stdout is exactly as specified"
expect_stderr_contains 'parse-opts.sh: option -o needs a value' "missing short value: stderr explains the problem"

run_answer '--include'
expect_exit 2 "missing long value: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing long value: stdout is exactly as specified"
expect_stderr_contains 'parse-opts.sh: option --include needs a value' "missing long value: stderr explains the problem"

finish
