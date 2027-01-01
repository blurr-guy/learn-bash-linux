#!/usr/bin/env bash
# Checker for 29-debugging/ex04 — Recursive syntax scan
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf tree && mkdir -p tree/sub tree/dir.sh && printf 'echo a\n' > tree/a.sh && printf 'if then\n' > 'tree/sub/bad file.sh' && printf 'echo c\n' > tree/sub/c.sh && printf 'echo no\n' > tree/skip.txt )
run_answer 'tree'
expect_exit 1 "nested mixed with spaces: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
ok tree/a.sh
fail tree/sub/bad file.sh
ok tree/sub/c.sh
ok=2 fail=1

UBL_OUT
)" "nested mixed with spaces: stdout is exactly as specified"
expect_stderr_empty "nested mixed with spaces: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf src && mkdir -p src/x/y && printf 'echo one\n' > src/one.sh && printf 'echo two\n' > src/x/y/two.sh )
run_answer 'src'
expect_exit 0 "all ok nested: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ok src/one.sh
ok src/x/y/two.sh
ok=2 fail=0

UBL_OUT
)" "all ok nested: stdout is exactly as specified"
expect_stderr_empty "all ok nested: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf empty && mkdir -p empty && printf 'x\n' > empty/readme.md )
run_answer 'empty'
expect_exit 0 "no matching files: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ok=0 fail=0

UBL_OUT
)" "no matching files: stdout is exactly as specified"
expect_stderr_empty "no matching files: nothing is written to stderr"

run_answer 'ghostdir'
expect_exit 1 "missing directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing directory: stdout is exactly as specified"
expect_stderr_contains 'syntax-scan.sh: not a directory: ghostdir' "missing directory: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: syntax-scan.sh DIR' "usage: stderr explains the problem"

finish
