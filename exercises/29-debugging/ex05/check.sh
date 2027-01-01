#!/usr/bin/env bash
# Checker for 29-debugging/ex05 — Traced script runner
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'echo one\necho two\n' > child.sh )
run_answer 'child.sh'
expect_exit 0 "successful child: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
one
two
status=0
captured=2

UBL_OUT
)" "successful child: stdout is exactly as specified"
expect_stderr_contains '+ echo one' "successful child: stderr explains the problem"
expect_stderr_contains '+ echo two' "successful child: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'echo before\nexit 6\necho after\n' > fail.sh )
run_answer 'fail.sh'
expect_exit 0 "failing child still wrapper exit 0: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
before
status=6
captured=2

UBL_OUT
)" "failing child still wrapper exit 0: stdout is exactly as specified"
expect_stderr_contains '+ exit 6' "failing child still wrapper exit 0: stderr explains the problem"

( cd "$CHECK_SCRATCH" && cat > args.sh <<'EOF'
printf 'argc=%s arg1=[%s] arg2=[%s]\n' "$#" "$1" "$2"
EOF
 )
run_answer 'args.sh' 'a b' ''
expect_exit 0 "arguments with spaces and empty forwarded: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
argc=2 arg1=[a b] arg2=[]
status=0
captured=1

UBL_OUT
)" "arguments with spaces and empty forwarded: stdout is exactly as specified"
expect_stderr_contains 'argc=%s arg1=[%s] arg2=[%s]' "arguments with spaces and empty forwarded: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'echo oops >&2\necho done\n' > noisy.sh )
run_answer 'noisy.sh'
expect_exit 0 "child own stderr captured too: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
done
status=0
captured=3

UBL_OUT
)" "child own stderr captured too: stdout is exactly as specified"
expect_stderr_contains 'oops' "child own stderr captured too: stderr explains the problem"

run_answer 'ghost.sh'
expect_exit 1 "missing script: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing script: stdout is exactly as specified"
expect_stderr_contains 'traced-run.sh: cannot read: ghost.sh' "missing script: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: traced-run.sh SCRIPT [ARG...]' "usage: stderr explains the problem"

finish
