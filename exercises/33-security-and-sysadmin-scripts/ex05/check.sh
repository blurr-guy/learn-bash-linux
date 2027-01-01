#!/usr/bin/env bash
# Checker for 33-security-and-sysadmin-scripts/ex05 — Special-bit permission audit
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf audit && mkdir -p audit/sub && printf 'a\n' > audit/clean.txt && printf 'b\n' > audit/writable.txt && printf 'c\n' > audit/suid.bin && printf 'd\n' > audit/sub/sgid.bin && chmod 644 audit/clean.txt && chmod 666 audit/writable.txt && chmod 4755 audit/suid.bin && chmod 2755 audit/sub/sgid.bin )
run_answer 'audit'
expect_exit 0 "three kinds of findings sorted: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
setgid 2755 audit/sub/sgid.bin
setuid 4755 audit/suid.bin
world-writable 666 audit/writable.txt
files=4 findings=3

UBL_OUT
)" "three kinds of findings sorted: stdout is exactly as specified"
expect_stderr_empty "three kinds of findings sorted: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf audit2 && mkdir -p audit2 && printf 'x\n' > audit2/all.bin && chmod 6755 audit2/all.bin )
run_answer 'audit2'
expect_exit 0 "combined bits emit in order: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
setuid 6755 audit2/all.bin
setgid 6755 audit2/all.bin
files=1 findings=2

UBL_OUT
)" "combined bits emit in order: stdout is exactly as specified"
expect_stderr_empty "combined bits emit in order: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf audit3 && mkdir -p audit3 && printf 'x\n' > audit3/both && chmod 4666 audit3/both )
run_answer 'audit3'
expect_exit 0 "world writable and setuid combination: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
world-writable 4666 audit3/both
setuid 4666 audit3/both
files=1 findings=2

UBL_OUT
)" "world writable and setuid combination: stdout is exactly as specified"
expect_stderr_empty "world writable and setuid combination: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf 'audit room' && mkdir -p 'audit room/sub dir' && printf 'x\n' > 'audit room/a file' && chmod 666 'audit room/a file' && chmod 2777 'audit room/sub dir' && ln -s 'a file' 'audit room/link' )
run_answer 'audit room'
expect_exit 0 "directories and symlinks ignored with spaces in names: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
world-writable 666 audit room/a file
files=1 findings=1

UBL_OUT
)" "directories and symlinks ignored with spaces in names: stdout is exactly as specified"
expect_stderr_empty "directories and symlinks ignored with spaces in names: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf empty && mkdir -p empty )
run_answer 'empty'
expect_exit 0 "empty directory: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
files=0 findings=0

UBL_OUT
)" "empty directory: stdout is exactly as specified"
expect_stderr_empty "empty directory: nothing is written to stderr"

run_answer 'ghostdir'
expect_exit 1 "missing directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing directory: stdout is exactly as specified"
expect_stderr_contains 'perm-audit.sh: not a directory: ghostdir' "missing directory: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: perm-audit.sh DIR' "usage: stderr explains the problem"

finish
