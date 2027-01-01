#!/usr/bin/env bash
# Checker for 16-path-environment-and-packages/ex04 — PATH shadowing report
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf d1 d2 d3 && mkdir -p d1 d2 d3 && printf '#!/bin/sh\n' > d1/tool && printf '#!/bin/sh\n' > d2/tool && printf '#!/bin/sh\n' > d3/tool && chmod +x d1/tool d2/tool d3/tool )
run_answer 'd1::d2:tests:d3' 'tool'
expect_exit 0 "two shadows with empty entry: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1 d1/tool
2 d2/tool
4 d3/tool
winner=d1

UBL_OUT
)" "two shadows with empty entry: stdout is exactly as specified"
expect_stderr_empty "two shadows with empty entry: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf d1 d2 && mkdir -p d1 d2 && printf 'x\n' > d1/tool && printf '#!/bin/sh\n' > d2/tool && chmod +x d2/tool )
run_answer 'd1:d2' 'tool'
expect_exit 0 "non-executable ignored: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
2 d2/tool
winner=d2

UBL_OUT
)" "non-executable ignored: stdout is exactly as specified"
expect_stderr_empty "non-executable ignored: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf d1 && mkdir -p d1 && mkdir -p d1/tool )
run_answer 'd1' 'tool'
expect_exit 1 "no match: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
not-found tool

UBL_OUT
)" "no match: stdout is exactly as specified"
expect_stderr_empty "no match: nothing is written to stderr"

run_answer 'd1' ''
expect_exit 2 "bad command: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad command: stdout is exactly as specified"
expect_stderr_contains 'shadow.sh: bad command: ' "bad command: stderr explains the problem"

run_answer 'd1'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: shadow.sh SEARCHPATH COMMAND' "usage: stderr explains the problem"

finish
