#!/usr/bin/env bash
# Checker for 35-c-projects-and-make/ex04 — Calculator project generator
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf proj )
run_answer 'proj' 'add' '2' '3'
expect_exit 0 "add builds multi file project: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
result=5

UBL_OUT
)" "add builds multi file project: stdout is exactly as specified"
expect_stderr_empty "add builds multi file project: nothing is written to stderr"
expect_file_exists 'proj/Makefile' "add builds multi file project: proj/Makefile was created"
expect_file_contains 'proj/Makefile' '-Wall -Wextra -Werror' "add builds multi file project: proj/Makefile contains -Wall -Wextra -Werror"
expect_file_contains 'proj/Makefile' '%.o: %.c calc.h' "add builds multi file project: proj/Makefile contains %.o: %.c calc.h"
expect_file_contains 'proj/Makefile' 'clean:' "add builds multi file project: proj/Makefile contains clean:"
expect_file_contains 'proj/Makefile' '.PHONY: all clean' "add builds multi file project: proj/Makefile contains .PHONY: all clean"
expect_file_exists 'proj/calc.h' "add builds multi file project: proj/calc.h was created"
expect_file_exists 'proj/calc.c' "add builds multi file project: proj/calc.c was created"
expect_file_exists 'proj/main.c' "add builds multi file project: proj/main.c was created"
expect_file_exists 'proj/Makefile' "add builds multi file project: proj/Makefile was created"
expect_file_exists 'proj/main.o' "add builds multi file project: proj/main.o was created"
expect_file_exists 'proj/calc.o' "add builds multi file project: proj/calc.o was created"
expect_file_exists 'proj/calc' "add builds multi file project: proj/calc was created"
run_in_scratch make -s -C proj clean
expect_file_missing proj/calc 'clean removes executable'
expect_file_missing proj/main.o 'clean removes main.o'
expect_file_missing proj/calc.o 'clean removes calc.o'
expect_file_exists proj/calc.c 'clean preserves calc.c'
expect_file_exists proj/calc.h 'clean preserves calc.h'
run_in_scratch make -s -C proj
expect_file_exists proj/calc 'make rebuilds calc after clean'

( cd "$CHECK_SCRATCH" && rm -rf proj )
run_answer 'proj' 'sub' '10' '4'
expect_exit 0 "subtraction with negative result: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
result=6

UBL_OUT
)" "subtraction with negative result: stdout is exactly as specified"
expect_stderr_empty "subtraction with negative result: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf proj )
run_answer 'proj' 'mul' '-3' '7'
expect_exit 0 "multiplication with negative operand: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
result=-21

UBL_OUT
)" "multiplication with negative operand: stdout is exactly as specified"
expect_stderr_empty "multiplication with negative operand: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf proj )
run_answer 'proj' 'div' '6' '3'
expect_exit 2 "invalid operation: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "invalid operation: stdout is exactly as specified"
expect_stderr_contains 'calc: usage: calc add|sub|mul A B' "invalid operation: stderr explains the problem"

( cd "$CHECK_SCRATCH" && rm -rf proj )
run_answer 'proj' 'add' 'x' '3'
expect_exit 2 "invalid operand: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "invalid operand: stdout is exactly as specified"
expect_stderr_contains 'calc: usage: calc add|sub|mul A B' "invalid operand: stderr explains the problem"

( cd "$CHECK_SCRATCH" && rm -rf proj )
run_answer 'proj' 'add' '2'
expect_exit 2 "missing operand: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing operand: stdout is exactly as specified"
expect_stderr_contains 'calc: usage: calc add|sub|mul A B' "missing operand: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'blocker\n' > blocker )
run_answer 'blocker' 'add' '1' '2'
expect_exit 1 "directory is a file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "directory is a file: stdout is exactly as specified"
expect_stderr_contains 'create-calc.sh: cannot create: blocker' "directory is a file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: create-calc.sh DIR [ARG...]' "usage: stderr explains the problem"

finish
