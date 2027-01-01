#!/usr/bin/env bash
# Checker for 34-c-vi-and-gcc/ex06 — Recursive C checker
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf tree )
( cd "$CHECK_SCRATCH" && mkdir -p tree/sub tree/empty )
( cd "$CHECK_SCRATCH" && cat > tree/b.c <<'EOF'
int main(void) { return 0; }
EOF
 )
( cd "$CHECK_SCRATCH" && cat > tree/a.c <<'EOF'
int main(void) { return 0; }
EOF
 )
( cd "$CHECK_SCRATCH" && cat > tree/sub/c.c <<'EOF'
#include <stdio.h>
int main(void) { puts("ok"); return 0; }
EOF
 )
run_answer 'tree'
expect_exit 0 "all clean nested and sorted: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ok tree/a.c
ok tree/b.c
ok tree/sub/c.c
ok=3 fail=0

UBL_OUT
)" "all clean nested and sorted: stdout is exactly as specified"
expect_stderr_empty "all clean nested and sorted: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf tree2 )
( cd "$CHECK_SCRATCH" && mkdir -p tree2/sub )
( cd "$CHECK_SCRATCH" && cat > tree2/good.c <<'EOF'
int main(void) { return 0; }
EOF
 )
( cd "$CHECK_SCRATCH" && cat > tree2/bad.c <<'EOF'
#include <stdio.h>
int main(void) { int unused = 1; puts("x"); return 0; }
EOF
 )
( cd "$CHECK_SCRATCH" && cat > 'tree2/sub/space file.c' <<'EOF'
#include <stdio.h>
int main(void) { printf("%d\n", "nope"); return 0; }
EOF
 )
( cd "$CHECK_SCRATCH" && cat > tree2/not-c.txt <<'EOF'
this is not C at all !!!
EOF
 )
( cd "$CHECK_SCRATCH" && cat > tree2/header.h <<'EOF'
#error ignored header
EOF
 )
run_answer 'tree2'
expect_exit 1 "mixed failures spaces and ignored files: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
fail tree2/bad.c
ok tree2/good.c
fail tree2/sub/space file.c
ok=1 fail=2

UBL_OUT
)" "mixed failures spaces and ignored files: stdout is exactly as specified"
expect_stderr_empty "mixed failures spaces and ignored files: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf empty && mkdir -p empty )
run_answer 'empty'
expect_exit 0 "empty directory: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ok=0 fail=0

UBL_OUT
)" "empty directory: stdout is exactly as specified"
expect_stderr_empty "empty directory: nothing is written to stderr"

run_answer 'ghost'
expect_exit 1 "missing directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing directory: stdout is exactly as specified"
expect_stderr_contains 'c-check.sh: not a directory: ghost' "missing directory: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'int main(void) { return 0; }
' > plain.c )
run_answer 'plain.c'
expect_exit 1 "plain file passed as directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "plain file passed as directory: stdout is exactly as specified"
expect_stderr_contains 'c-check.sh: not a directory: plain.c' "plain file passed as directory: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: c-check.sh DIR' "usage: stderr explains the problem"

finish
