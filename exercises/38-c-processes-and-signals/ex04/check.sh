#!/usr/bin/env bash
# Checker for 38-c-processes-and-signals/ex04 — Pipe stream sum
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '1'
expect_exit 0 "one value: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
received=1 sum=1

UBL_OUT
)" "one value: stdout is exactly as specified"
expect_stderr_empty "one value: nothing is written to stderr"

run_answer '4'
expect_exit 0 "four values: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
received=4 sum=30

UBL_OUT
)" "four values: stdout is exactly as specified"
expect_stderr_empty "four values: nothing is written to stderr"

run_answer '5'
expect_exit 0 "five values: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
received=5 sum=55

UBL_OUT
)" "five values: stdout is exactly as specified"
expect_stderr_empty "five values: nothing is written to stderr"

run_answer '10'
expect_exit 0 "ten values: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
received=10 sum=385

UBL_OUT
)" "ten values: stdout is exactly as specified"
expect_stderr_empty "ten values: nothing is written to stderr"

run_answer '010'
expect_exit 0 "leading zeros canonical: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
received=10 sum=385

UBL_OUT
)" "leading zeros canonical: stdout is exactly as specified"
expect_stderr_empty "leading zeros canonical: nothing is written to stderr"

run_answer '1000'
expect_exit 0 "maximum stream: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
received=1000 sum=333833500

UBL_OUT
)" "maximum stream: stdout is exactly as specified"
expect_stderr_empty "maximum stream: nothing is written to stderr"

run_answer '0'
expect_exit 2 "zero rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "zero rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: pipe-stream.sh N' "zero rejected: stderr explains the problem"

run_answer '1001'
expect_exit 2 "too large rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "too large rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: pipe-stream.sh N' "too large rejected: stderr explains the problem"

run_answer 'abc'
expect_exit 2 "non numeric rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "non numeric rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: pipe-stream.sh N' "non numeric rejected: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: pipe-stream.sh N' "usage: stderr explains the problem"

finish
