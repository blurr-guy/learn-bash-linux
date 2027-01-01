#!/usr/bin/env bash
# Checker for 15-system-info-and-disks/ex06 — Directory usage inventory
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && mkdir -p data/alpha/nested data/beta data/empty && printf '12345' > data/alpha/a && printf '123' > data/alpha/nested/b && printf '1234567' > data/beta/c && printf 'xx' > data/rootfile && ln -s alpha data/link )
run_answer 'data'
expect_exit 0 "two subdirs with nested files and symlink: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
8 alpha
7 beta
0 empty
total=15 dirs=3

UBL_OUT
)" "two subdirs with nested files and symlink: stdout is exactly as specified"
expect_stderr_empty "two subdirs with nested files and symlink: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && mkdir -p root/.hidden 'root/my dir' && printf 'abcd' > root/.hidden/x && printf 'ab' > 'root/my dir/y' )
run_answer 'root'
expect_exit 0 "hidden directory and spaces: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
4 .hidden
2 my dir
total=6 dirs=2

UBL_OUT
)" "hidden directory and spaces: stdout is exactly as specified"
expect_stderr_empty "hidden directory and spaces: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && mkdir -p flat && printf x > flat/file )
run_answer 'flat'
expect_exit 0 "no subdirectories: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
total=0 dirs=0

UBL_OUT
)" "no subdirectories: stdout is exactly as specified"
expect_stderr_empty "no subdirectories: nothing is written to stderr"

run_answer 'ghost'
expect_exit 2 "missing directory: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing directory: stdout is exactly as specified"
expect_stderr_contains 'not a directory: ghost' "missing directory: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: dir-usage.sh DIR' "usage: stderr explains the problem"

finish
