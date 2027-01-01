#!/usr/bin/env bash
# Checker for 24-loops/ex05 — Directory inventory
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf inv && mkdir -p inv/sub/deep && printf '123456' > 'inv/big one.txt' && printf 'xx' > inv/sub/small && printf 'yy' > inv/sub/deep/aa && printf 'zz' > inv/sub/deep/bb )
run_answer 'inv'
expect_exit 0 "nested files including space name: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
files=4
dirs=2
largest=big one.txt

UBL_OUT
)" "nested files including space name: stdout is exactly as specified"
expect_stderr_empty "nested files including space name: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf tie && mkdir -p tie/sub && printf '12' > tie/zed && printf '34' > tie/aaa && printf '56' > tie/sub/mid )
run_answer 'tie'
expect_exit 0 "tie picks smaller basename: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
files=3
dirs=1
largest=aaa

UBL_OUT
)" "tie picks smaller basename: stdout is exactly as specified"
expect_stderr_empty "tie picks smaller basename: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf empty && mkdir -p empty )
run_answer 'empty'
expect_exit 0 "empty directory: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
files=0
dirs=0
largest=-

UBL_OUT
)" "empty directory: stdout is exactly as specified"
expect_stderr_empty "empty directory: nothing is written to stderr"

run_answer 'ghostdir'
expect_exit 1 "missing directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing directory: stdout is exactly as specified"
expect_stderr_contains 'inventory.sh: not a directory: ghostdir' "missing directory: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: inventory.sh DIR' "usage: stderr explains the problem"

finish
