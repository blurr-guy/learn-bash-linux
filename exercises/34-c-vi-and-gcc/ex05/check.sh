#!/usr/bin/env bash
# Checker for 34-c-vi-and-gcc/ex05 — Warning gate
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && cat > clean.c <<'EOF'
#include <stdio.h>
int main(void) { puts("ok"); return 0; }
EOF
 )
run_answer 'clean.c'
expect_exit 0 "clean source: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
clean

UBL_OUT
)" "clean source: stdout is exactly as specified"
expect_stderr_empty "clean source: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && cat > warn.c <<'EOF'
#include <stdio.h>
int main(void) { int unused = 1; puts("ok"); return 0; }
EOF
 )
run_answer 'warn.c'
expect_exit 1 "unused variable fails: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
warned

UBL_OUT
)" "unused variable fails: stdout is exactly as specified"
expect_stderr_empty "unused variable fails: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && cat > fmt.c <<'EOF'
#include <stdio.h>
int main(void) { printf("%d\n", "nope"); return 0; }
EOF
 )
run_answer 'fmt.c'
expect_exit 1 "format mismatch fails: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
warned

UBL_OUT
)" "format mismatch fails: stdout is exactly as specified"
expect_stderr_empty "format mismatch fails: nothing is written to stderr"

run_answer 'ghost.c'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'warning-gate.sh: cannot read: ghost.c' "missing file: stderr explains the problem"

( cd "$CHECK_SCRATCH" && mkdir -p srcdir )
run_answer 'srcdir'
expect_exit 1 "directory is not readable source: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "directory is not readable source: stdout is exactly as specified"
expect_stderr_contains 'warning-gate.sh: cannot read: srcdir' "directory is not readable source: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: warning-gate.sh FILE' "usage: stderr explains the problem"

finish
