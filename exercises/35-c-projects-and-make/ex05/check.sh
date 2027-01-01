#!/usr/bin/env bash
# Checker for 35-c-projects-and-make/ex05 — Incremental rebuild demonstration
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf demo )
run_answer 'demo'
expect_exit 0 "rebuilds all objects after header change: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
compile main.o
compile alpha.o
compile beta.o
link app
alpha=11 beta=12 total=23
compile main.o
compile alpha.o
compile beta.o
link app
alpha=21 beta=22 total=43

UBL_OUT
)" "rebuilds all objects after header change: stdout is exactly as specified"
expect_stderr_empty "rebuilds all objects after header change: nothing is written to stderr"
expect_file_exists 'demo/Makefile' "rebuilds all objects after header change: demo/Makefile was created"
expect_file_contains 'demo/Makefile' '-Wall -Wextra -Werror' "rebuilds all objects after header change: demo/Makefile contains -Wall -Wextra -Werror"
expect_file_contains 'demo/Makefile' '%.o: %.c shared.h' "rebuilds all objects after header change: demo/Makefile contains %.o: %.c shared.h"
expect_file_contains 'demo/Makefile' 'clean:' "rebuilds all objects after header change: demo/Makefile contains clean:"
expect_file_contains 'demo/Makefile' '.PHONY: clean' "rebuilds all objects after header change: demo/Makefile contains .PHONY: clean"
expect_file_exists 'demo/shared.h' "rebuilds all objects after header change: demo/shared.h was created"
expect_file_exists 'demo/alpha.c' "rebuilds all objects after header change: demo/alpha.c was created"
expect_file_exists 'demo/beta.c' "rebuilds all objects after header change: demo/beta.c was created"
expect_file_exists 'demo/main.c' "rebuilds all objects after header change: demo/main.c was created"
expect_file_exists 'demo/Makefile' "rebuilds all objects after header change: demo/Makefile was created"
expect_file_exists 'demo/app' "rebuilds all objects after header change: demo/app was created"
run_in_scratch make -s -C demo clean
expect_file_missing demo/app 'clean removes app'
expect_file_missing demo/main.o 'clean removes main.o'
expect_file_missing demo/alpha.o 'clean removes alpha.o'
expect_file_missing demo/beta.o 'clean removes beta.o'
expect_file_exists demo/shared.h 'clean preserves shared.h'

( cd "$CHECK_SCRATCH" && printf 'blocker\n' > blocker )
run_answer 'blocker'
expect_exit 1 "directory is a file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "directory is a file: stdout is exactly as specified"
expect_stderr_contains 'rebuild-demo.sh: cannot create: blocker' "directory is a file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "missing argument: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing argument: stdout is exactly as specified"
expect_stderr_contains 'usage: rebuild-demo.sh DIR' "missing argument: stderr explains the problem"

run_answer ''
expect_exit 2 "empty directory argument: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty directory argument: stdout is exactly as specified"
expect_stderr_contains 'usage: rebuild-demo.sh DIR' "empty directory argument: stderr explains the problem"

finish
