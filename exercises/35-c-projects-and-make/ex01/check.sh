#!/usr/bin/env bash
# Checker for 35-c-projects-and-make/ex01 — Minimal project generator
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'proj' 'Ada'
expect_exit 0 "basic greeting and artifacts: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
Hello, Ada!

UBL_OUT
)" "basic greeting and artifacts: stdout is exactly as specified"
expect_stderr_empty "basic greeting and artifacts: nothing is written to stderr"
expect_file_exists 'proj/Makefile' "basic greeting and artifacts: proj/Makefile was created"
expect_file_contains 'proj/Makefile' 'CC ?= gcc' "basic greeting and artifacts: proj/Makefile contains CC ?= gcc"
expect_file_contains 'proj/Makefile' '-Wall' "basic greeting and artifacts: proj/Makefile contains -Wall"
expect_file_contains 'proj/Makefile' 'clean:' "basic greeting and artifacts: proj/Makefile contains clean:"
expect_file_contains 'proj/Makefile' '.PHONY' "basic greeting and artifacts: proj/Makefile contains .PHONY"
expect_file_exists 'proj/main.c' "basic greeting and artifacts: proj/main.c was created"
expect_file_exists 'proj/Makefile' "basic greeting and artifacts: proj/Makefile was created"
expect_file_exists 'proj/greeter' "basic greeting and artifacts: proj/greeter was created"

run_answer 'my proj' 'Grace O'\''Brien'
expect_exit 0 "path with spaces and apostrophe name: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
Hello, Grace O'Brien!

UBL_OUT
)" "path with spaces and apostrophe name: stdout is exactly as specified"
expect_stderr_empty "path with spaces and apostrophe name: nothing is written to stderr"
expect_file_exists 'my proj/main.c' "path with spaces and apostrophe name: my proj/main.c was created"
expect_file_exists 'my proj/Makefile' "path with spaces and apostrophe name: my proj/Makefile was created"
expect_file_exists 'my proj/greeter' "path with spaces and apostrophe name: my proj/greeter was created"

run_answer 'proj'
expect_exit 2 "missing arguments: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing arguments: stdout is exactly as specified"
expect_stderr_contains 'usage: make-hello.sh DIR NAME' "missing arguments: stderr explains the problem"

run_answer 'proj' ''
expect_exit 2 "empty name: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty name: stdout is exactly as specified"
expect_stderr_contains 'usage: make-hello.sh DIR NAME' "empty name: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'blocker\n' > blocker )
run_answer 'blocker' 'Ada'
expect_exit 1 "directory path is a file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "directory path is a file: stdout is exactly as specified"
expect_stderr_contains 'make-hello.sh: cannot create: blocker' "directory path is a file: stderr explains the problem"

finish
