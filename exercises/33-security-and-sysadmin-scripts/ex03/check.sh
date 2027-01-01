#!/usr/bin/env bash
# Checker for 33-security-and-sysadmin-scripts/ex03 — World-writable file audit
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf tree && mkdir -p tree/sub && printf 'a\n' > tree/clean.txt && printf 'b\n' > tree/open.txt && printf 'c\n' > tree/sub/also.txt && chmod 644 tree/clean.txt && chmod 666 tree/open.txt && chmod 646 tree/sub/also.txt )
run_answer 'tree'
expect_exit 0 "finds world-writable regular files sorted: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ww 666 tree/open.txt
ww 646 tree/sub/also.txt
count=2

UBL_OUT
)" "finds world-writable regular files sorted: stdout is exactly as specified"
expect_stderr_empty "finds world-writable regular files sorted: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf t2 && mkdir -p t2/open-dir && printf 'x\n' > t2/real.txt && chmod 777 t2/open-dir && chmod 644 t2/real.txt && ln -s real.txt t2/link.txt && printf 'y\n' > t2/target.txt && chmod 666 t2/target.txt && ln -s target.txt t2/otherlink.txt )
run_answer 't2'
expect_exit 0 "directories and symlinks ignored: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ww 666 t2/target.txt
count=1

UBL_OUT
)" "directories and symlinks ignored: stdout is exactly as specified"
expect_stderr_empty "directories and symlinks ignored: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf 'my tree' && mkdir -p 'my tree/sub dir' && printf 'x\n' > 'my tree/b file.txt' && printf 'y\n' > 'my tree/sub dir/a file.txt' && chmod 666 'my tree/b file.txt' 'my tree/sub dir/a file.txt' )
run_answer 'my tree'
expect_exit 0 "spaces and nested path sorted: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ww 666 my tree/b file.txt
ww 666 my tree/sub dir/a file.txt
count=2

UBL_OUT
)" "spaces and nested path sorted: stdout is exactly as specified"
expect_stderr_empty "spaces and nested path sorted: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf t3 && mkdir -p t3 && printf 'x\n' > t3/a.txt && chmod 644 t3/a.txt )
run_answer 't3'
expect_exit 0 "none found: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=0

UBL_OUT
)" "none found: stdout is exactly as specified"
expect_stderr_empty "none found: nothing is written to stderr"

run_answer 'ghostdir'
expect_exit 1 "missing directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing directory: stdout is exactly as specified"
expect_stderr_contains 'world-writable.sh: not a directory: ghostdir' "missing directory: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'x\n' > afile )
run_answer 'afile'
expect_exit 1 "file instead of directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "file instead of directory: stdout is exactly as specified"
expect_stderr_contains 'world-writable.sh: not a directory: afile' "file instead of directory: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: world-writable.sh DIR' "usage: stderr explains the problem"

finish
