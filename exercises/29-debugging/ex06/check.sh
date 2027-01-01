#!/usr/bin/env bash
# Checker for 29-debugging/ex06 — Executed line tracer
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && cat > linear.sh <<'EOF'
echo one
x=2
echo "x=$x"
EOF
 )
run_answer 'linear.sh'
expect_exit 0 "linear script traces each line once: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
one
x=2
status=0
line 1
line 2
line 3
lines=3

UBL_OUT
)" "linear script traces each line once: stdout is exactly as specified"
expect_stderr_contains '@1: echo one' "linear script traces each line once: stderr explains the problem"
expect_stderr_contains '@3: echo x=2' "linear script traces each line once: stderr explains the problem"

( cd "$CHECK_SCRATCH" && cat > loop.sh <<'EOF'
n=2
for ((i = 1; i <= n; i++)); do
  echo "i=$i"
done
echo done
EOF
 )
run_answer 'loop.sh'
expect_exit 0 "loop lines deduplicated: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
i=1
i=2
done
status=0
line 1
line 2
line 3
line 5
lines=4

UBL_OUT
)" "loop lines deduplicated: stdout is exactly as specified"
expect_stderr_contains '@2: (( i++ ))' "loop lines deduplicated: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'echo before\nexit 4\necho after\n' > early.sh )
run_answer 'early.sh'
expect_exit 4 "early exit preserves failing status: exits with status 4"
expect_stdout_eq "$(cat <<'UBL_OUT'
before
status=4
line 1
line 2
lines=2

UBL_OUT
)" "early exit preserves failing status: stdout is exactly as specified"
expect_stderr_contains '@2: exit 4' "early exit preserves failing status: stderr explains the problem"

( cd "$CHECK_SCRATCH" && cat > arg.sh <<'EOF'
echo "arg=$1"
EOF
 )
run_answer 'arg.sh' 'two words'
expect_exit 0 "arguments forwarded: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
arg=two words
status=0
line 1
lines=1

UBL_OUT
)" "arguments forwarded: stdout is exactly as specified"
expect_stderr_contains 'arg=two words' "arguments forwarded: stderr explains the problem"

run_answer 'ghost.sh'
expect_exit 1 "missing script: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing script: stdout is exactly as specified"
expect_stderr_contains 'line-trace.sh: cannot read: ghost.sh' "missing script: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: line-trace.sh SCRIPT [ARG...]' "usage: stderr explains the problem"

finish
