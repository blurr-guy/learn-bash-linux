#!/usr/bin/env bash
# Checker for 16-path-environment-and-packages/ex01 — Which PATH entry wins
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf d1 d2 && mkdir -p d1 d2 && printf '#!/bin/sh\n' > d1/tool && printf '#!/bin/sh\n' > d2/tool && chmod +x d1/tool d2/tool )
run_answer 'd2:d1' 'tool'
expect_exit 0 "first match wins: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
d2

UBL_OUT
)" "first match wins: stdout is exactly as specified"
expect_stderr_empty "first match wins: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf d1 d2 && mkdir -p d1 d2 && printf 'x\n' > d1/tool && printf '#!/bin/sh\n' > d2/tool && chmod +x d2/tool )
run_answer 'd1:d2' 'tool'
expect_exit 0 "non-executable skipped: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
d2

UBL_OUT
)" "non-executable skipped: stdout is exactly as specified"
expect_stderr_empty "non-executable skipped: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf d1 d2 && mkdir -p d1/tool d2 && printf '#!/bin/sh\n' > d2/tool && chmod +x d2/tool )
run_answer '::d1::d2' 'tool'
expect_exit 0 "directory with same name ignored and empty entries skipped: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
d2

UBL_OUT
)" "directory with same name ignored and empty entries skipped: stdout is exactly as specified"
expect_stderr_empty "directory with same name ignored and empty entries skipped: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf d1 && mkdir -p d1 )
run_answer 'd1' 'ghost'
expect_exit 1 "not found exits 1: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
not-found ghost

UBL_OUT
)" "not found exits 1: stdout is exactly as specified"
expect_stderr_empty "not found exits 1: nothing is written to stderr"

run_answer 'd1' 'a/b'
expect_exit 2 "bad command with slash: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad command with slash: stdout is exactly as specified"
expect_stderr_contains 'which-dir.sh: bad command: a/b' "bad command with slash: stderr explains the problem"

run_answer 'd1'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: which-dir.sh PATHSTRING COMMAND' "usage: stderr explains the problem"

finish
