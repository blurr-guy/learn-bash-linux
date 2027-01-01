#!/usr/bin/env bash
# Checker for 35-c-projects-and-make/ex02 — Makefile for an existing source
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf proj && mkdir -p proj && cat > proj/main.c <<'EOF'
#include <stdio.h>
int main(void) { puts("ready"); return 0; }
EOF
 )
run_answer 'proj'
expect_exit 0 "existing project builds and runs: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ready

UBL_OUT
)" "existing project builds and runs: stdout is exactly as specified"
expect_stderr_empty "existing project builds and runs: nothing is written to stderr"
expect_file_exists 'proj/Makefile' "existing project builds and runs: proj/Makefile was created"
expect_file_contains 'proj/Makefile' '-Wall -Wextra -Werror' "existing project builds and runs: proj/Makefile contains -Wall -Wextra -Werror"
expect_file_contains 'proj/Makefile' 'clean:' "existing project builds and runs: proj/Makefile contains clean:"
expect_file_contains 'proj/Makefile' '.PHONY: all clean' "existing project builds and runs: proj/Makefile contains .PHONY: all clean"
expect_file_exists 'proj/Makefile' "existing project builds and runs: proj/Makefile was created"
expect_file_exists 'proj/main.o' "existing project builds and runs: proj/main.o was created"
expect_file_exists 'proj/app' "existing project builds and runs: proj/app was created"
run_in_scratch make -s -C proj clean
expect_file_missing proj/app 'clean removes the executable'
expect_file_missing proj/main.o 'clean removes the object file'
expect_file_exists proj/main.c 'clean preserves the source file'
run_in_scratch make -s -C proj
expect_file_exists proj/app 'make rebuilds the executable after clean'

( cd "$CHECK_SCRATCH" && rm -rf bad && mkdir -p bad && cat > bad/main.c <<'EOF'
#include <stdio.h>
int main(void) { int unused = 1; puts("x"); return 0; }
EOF
 )
run_answer 'bad'
expect_exit 1 "strict build failure hides compiler noise: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "strict build failure hides compiler noise: stdout is exactly as specified"
expect_stderr_contains 'make-build.sh: build failed: bad' "strict build failure hides compiler noise: stderr explains the problem"

( cd "$CHECK_SCRATCH" && mkdir -p emptyproj )
run_answer 'emptyproj'
expect_exit 1 "missing source: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing source: stdout is exactly as specified"
expect_stderr_contains 'make-build.sh: missing project: emptyproj' "missing source: stderr explains the problem"

run_answer 'ghost'
expect_exit 1 "directory is missing: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "directory is missing: stdout is exactly as specified"
expect_stderr_contains 'make-build.sh: missing project: ghost' "directory is missing: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'x\n' > plain )
run_answer 'plain'
expect_exit 1 "plain file is not project directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "plain file is not project directory: stdout is exactly as specified"
expect_stderr_contains 'make-build.sh: missing project: plain' "plain file is not project directory: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: make-build.sh DIR' "usage: stderr explains the problem"

finish
