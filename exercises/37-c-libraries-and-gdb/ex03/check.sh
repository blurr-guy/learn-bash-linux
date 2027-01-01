#!/usr/bin/env bash
# Checker for 37-c-libraries-and-gdb/ex03 — Object symbol report
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && cat > syms.c <<'EOF'
int alpha(int x) { return x + 1; }
int beta(int x) { return x + 2; }
EOF
 )
run_answer 'syms.c'
expect_exit 0 "two external functions: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
T alpha
T beta
count=2

UBL_OUT
)" "two external functions: stdout is exactly as specified"
expect_stderr_empty "two external functions: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && cat > mixed.c <<'EOF'
static int helper(int x) { return x * 2; }
int alpha(int x) { return helper(x) + 1; }
int beta(int x) { return helper(x) + 2; }
int counter = 7;
EOF
 )
run_answer 'mixed.c'
expect_exit 0 "static helper hidden and data included: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
T alpha
T beta
D counter
count=3

UBL_OUT
)" "static helper hidden and data included: stdout is exactly as specified"
expect_stderr_empty "static helper hidden and data included: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'typedef int number;\n' > empty.c )
run_answer 'empty.c'
expect_exit 0 "no external symbols: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=0

UBL_OUT
)" "no external symbols: stdout is exactly as specified"
expect_stderr_empty "no external symbols: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'int broken(void) { return ;\n' > bad.c )
run_answer 'bad.c'
expect_exit 1 "syntax error compile failed: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "syntax error compile failed: stdout is exactly as specified"
expect_stderr_contains 'object-symbols.sh: compile failed: bad.c' "syntax error compile failed: stderr explains the problem"

( cd "$CHECK_SCRATCH" && cat > warn.c <<'EOF'
int f(void) { int unused = 1; return 0; }
EOF
 )
run_answer 'warn.c'
expect_exit 1 "warning becomes compile failure: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "warning becomes compile failure: stdout is exactly as specified"
expect_stderr_contains 'object-symbols.sh: compile failed: warn.c' "warning becomes compile failure: stderr explains the problem"

run_answer 'ghost.c'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'object-symbols.sh: cannot read: ghost.c' "missing file: stderr explains the problem"

( cd "$CHECK_SCRATCH" && mkdir -p adir )
run_answer 'adir'
expect_exit 1 "directory cannot be read: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "directory cannot be read: stdout is exactly as specified"
expect_stderr_contains 'object-symbols.sh: cannot read: adir' "directory cannot be read: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: object-symbols.sh SRC' "usage: stderr explains the problem"

finish
