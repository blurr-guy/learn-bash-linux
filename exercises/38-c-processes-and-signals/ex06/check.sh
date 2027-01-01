#!/usr/bin/env bash
# Checker for 38-c-processes-and-signals/ex06 — Worker pool supervisor
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '1'
expect_exit 0 "one worker: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
worker 0 value=0 exit=0

UBL_OUT
)" "one worker: stdout is exactly as specified"
expect_stderr_empty "one worker: nothing is written to stderr"

run_answer '3'
expect_exit 0 "three workers with statuses: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
worker 0 value=0 exit=0
worker 1 value=1 exit=1
worker 2 value=4 exit=2

UBL_OUT
)" "three workers with statuses: stdout is exactly as specified"
expect_stderr_empty "three workers with statuses: nothing is written to stderr"

run_answer '5'
expect_exit 0 "five workers cycle statuses: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
worker 0 value=0 exit=0
worker 1 value=1 exit=1
worker 2 value=4 exit=2
worker 3 value=9 exit=3
worker 4 value=16 exit=0

UBL_OUT
)" "five workers cycle statuses: stdout is exactly as specified"
expect_stderr_empty "five workers cycle statuses: nothing is written to stderr"

run_answer '02'
expect_exit 0 "leading zeros canonical: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
worker 0 value=0 exit=0
worker 1 value=1 exit=1

UBL_OUT
)" "leading zeros canonical: stdout is exactly as specified"
expect_stderr_empty "leading zeros canonical: nothing is written to stderr"

run_answer '50'
expect_exit 0 "maximum pool: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
worker 0 value=0 exit=0
worker 1 value=1 exit=1
worker 2 value=4 exit=2
worker 3 value=9 exit=3
worker 4 value=16 exit=0
worker 5 value=25 exit=1
worker 6 value=36 exit=2
worker 7 value=49 exit=3
worker 8 value=64 exit=0
worker 9 value=81 exit=1
worker 10 value=100 exit=2
worker 11 value=121 exit=3
worker 12 value=144 exit=0
worker 13 value=169 exit=1
worker 14 value=196 exit=2
worker 15 value=225 exit=3
worker 16 value=256 exit=0
worker 17 value=289 exit=1
worker 18 value=324 exit=2
worker 19 value=361 exit=3
worker 20 value=400 exit=0
worker 21 value=441 exit=1
worker 22 value=484 exit=2
worker 23 value=529 exit=3
worker 24 value=576 exit=0
worker 25 value=625 exit=1
worker 26 value=676 exit=2
worker 27 value=729 exit=3
worker 28 value=784 exit=0
worker 29 value=841 exit=1
worker 30 value=900 exit=2
worker 31 value=961 exit=3
worker 32 value=1024 exit=0
worker 33 value=1089 exit=1
worker 34 value=1156 exit=2
worker 35 value=1225 exit=3
worker 36 value=1296 exit=0
worker 37 value=1369 exit=1
worker 38 value=1444 exit=2
worker 39 value=1521 exit=3
worker 40 value=1600 exit=0
worker 41 value=1681 exit=1
worker 42 value=1764 exit=2
worker 43 value=1849 exit=3
worker 44 value=1936 exit=0
worker 45 value=2025 exit=1
worker 46 value=2116 exit=2
worker 47 value=2209 exit=3
worker 48 value=2304 exit=0
worker 49 value=2401 exit=1

UBL_OUT
)" "maximum pool: stdout is exactly as specified"
expect_stderr_empty "maximum pool: nothing is written to stderr"

run_answer '0'
expect_exit 2 "zero count rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "zero count rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: spawn-workers.sh COUNT' "zero count rejected: stderr explains the problem"

run_answer '51'
expect_exit 2 "too large rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "too large rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: spawn-workers.sh COUNT' "too large rejected: stderr explains the problem"

run_answer 'many'
expect_exit 2 "non numeric rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "non numeric rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: spawn-workers.sh COUNT' "non numeric rejected: stderr explains the problem"

run_answer "$@"
expect_exit 2 "missing argument: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing argument: stdout is exactly as specified"
expect_stderr_contains 'usage: spawn-workers.sh COUNT' "missing argument: stderr explains the problem"

finish
