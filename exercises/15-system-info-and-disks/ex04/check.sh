#!/usr/bin/env bash
# Checker for 15-system-info-and-disks/ex04 — Largest regular files under a directory
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && mkdir -p tree/sub && printf '1234567890' > tree/big.bin && printf 'abc' > tree/a.txt && printf 'abcde' > tree/sub/c.txt && printf 'abc' > tree/a.txt && ln -s big.bin tree/link.bin )
run_answer 'tree' '3'
expect_exit 0 "top three with tie broken by path: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
10 tree/big.bin
5 tree/sub/c.txt
3 tree/a.txt

UBL_OUT
)" "top three with tie broken by path: stdout is exactly as specified"
expect_stderr_empty "top three with tie broken by path: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && mkdir -p f && printf 'xy' > f/one && printf 'z' > f/two )
run_answer 'f/' '10'
expect_exit 0 "fewer files than N: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
2 f/one
1 f/two

UBL_OUT
)" "fewer files than N: stdout is exactly as specified"
expect_stderr_empty "fewer files than N: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && mkdir -p f )
run_answer 'f' '0'
expect_exit 2 "bad N: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad N: stdout is exactly as specified"
expect_stderr_contains 'bad N: 0' "bad N: stderr explains the problem"

run_answer 'ghost' '2'
expect_exit 2 "missing directory: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing directory: stdout is exactly as specified"
expect_stderr_contains 'not a directory: ghost' "missing directory: stderr explains the problem"

run_answer 'only'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: largest-files.sh DIR N' "usage: stderr explains the problem"

finish
