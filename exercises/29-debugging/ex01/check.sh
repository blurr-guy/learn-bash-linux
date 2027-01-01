#!/usr/bin/env bash
# Checker for 29-debugging/ex01 — Syntax checker
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf sc && mkdir sc && printf 'echo good\n' > sc/good.sh && printf 'if [ -f x ]; then\n  echo yes\n' > sc/broken.sh && printf 'echo also good\n' > sc/also.sh )
run_answer 'sc/good.sh' 'sc/broken.sh' 'sc/also.sh'
expect_exit 1 "good and broken scripts: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
ok sc/good.sh
fail sc/broken.sh
ok sc/also.sh
failed=1

UBL_OUT
)" "good and broken scripts: stdout is exactly as specified"
expect_stderr_empty "good and broken scripts: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf ok && mkdir ok && printf 'for i in 1 2; do echo hi; done\n' > ok/a.sh && printf 'echo b\n' > ok/b.sh )
run_answer 'ok/a.sh' 'ok/b.sh'
expect_exit 0 "all valid: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ok ok/a.sh
ok ok/b.sh
failed=0

UBL_OUT
)" "all valid: stdout is exactly as specified"
expect_stderr_empty "all valid: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'echo "unterminated\n' > bad.sh )
run_answer 'bad.sh'
expect_exit 1 "bad quote counts: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
fail bad.sh
failed=1

UBL_OUT
)" "bad quote counts: stdout is exactly as specified"
expect_stderr_empty "bad quote counts: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'echo fine\n' > fine.sh )
run_answer 'fine.sh' 'ghost.sh'
expect_exit 1 "missing file aborts before output: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file aborts before output: stdout is exactly as specified"
expect_stderr_contains 'syntax-check.sh: cannot read: ghost.sh' "missing file aborts before output: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: syntax-check.sh FILE...' "usage: stderr explains the problem"

finish
