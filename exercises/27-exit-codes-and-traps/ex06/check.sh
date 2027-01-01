#!/usr/bin/env bash
# Checker for 27-exit-codes-and-traps/ex06 — Traced script with preserved status
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'echo hello\necho done\n' > ok.sh )
run_answer 'ok.sh'
expect_exit 0 "successful script: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
hello
done
status=0

UBL_OUT
)" "successful script: stdout is exactly as specified"
expect_stderr_contains '+ echo hello' "successful script: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'echo before\nexit 6\necho after\n' > bad.sh )
run_answer 'bad.sh'
expect_exit 0 "failing script preserves status: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
before
status=6

UBL_OUT
)" "failing script preserves status: stdout is exactly as specified"
expect_stderr_contains '+ exit 6' "failing script preserves status: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'x=1\necho done\n' > two.sh )
run_answer 'two.sh'
expect_exit 0 "trace goes to stderr not stdout: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
done
status=0

UBL_OUT
)" "trace goes to stderr not stdout: stdout is exactly as specified"
expect_stderr_contains 'x=1' "trace goes to stderr not stdout: stderr explains the problem"
expect_stderr_contains 'echo done' "trace goes to stderr not stdout: stderr explains the problem"

run_answer 'ghost.sh'
expect_exit 1 "missing script: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing script: stdout is exactly as specified"
expect_stderr_contains 'trace-run.sh: cannot read: ghost.sh' "missing script: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: trace-run.sh SCRIPT' "usage: stderr explains the problem"

finish
