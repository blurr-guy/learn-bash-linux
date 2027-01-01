#!/usr/bin/env bash
# Checker for 37-c-libraries-and-gdb/ex01 — Static library builder
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf proj )
run_answer 'proj' '7'
expect_exit 0 "static library square: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
square=49

UBL_OUT
)" "static library square: stdout is exactly as specified"
expect_stderr_empty "static library square: nothing is written to stderr"
expect_file_exists 'proj/include/calc.h' "static library square: proj/include/calc.h was created"
expect_file_contains 'proj/include/calc.h' 'int square(int n);' "static library square: proj/include/calc.h contains int square(int n);"
expect_file_exists 'proj/include/calc.h' "static library square: proj/include/calc.h was created"
expect_file_exists 'proj/calc.c' "static library square: proj/calc.c was created"
expect_file_exists 'proj/main.c' "static library square: proj/main.c was created"
expect_file_exists 'proj/lib/libcalc.a' "static library square: proj/lib/libcalc.a was created"
expect_file_exists 'proj/build/calc.o' "static library square: proj/build/calc.o was created"
expect_file_exists 'proj/app' "static library square: proj/app was created"
if run_in_scratch bash -c 'cd proj && ar t lib/libcalc.a | grep -qx "calc.o"'; then pass 'static archive contains calc.o'; else fail 'static archive contains calc.o'; fi

( cd "$CHECK_SCRATCH" && rm -rf proj )
run_answer 'proj' '0'
expect_exit 0 "zero square: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
square=0

UBL_OUT
)" "zero square: stdout is exactly as specified"
expect_stderr_empty "zero square: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf proj )
run_answer 'proj' '012'
expect_exit 0 "leading zeros accepted: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
square=144

UBL_OUT
)" "leading zeros accepted: stdout is exactly as specified"
expect_stderr_empty "leading zeros accepted: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf proj )
run_answer 'proj' '10000'
expect_exit 0 "upper boundary: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
square=100000000

UBL_OUT
)" "upper boundary: stdout is exactly as specified"
expect_stderr_empty "upper boundary: nothing is written to stderr"

run_answer 'proj' '10001'
expect_exit 2 "out of range rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "out of range rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: build-static.sh DIR N' "out of range rejected: stderr explains the problem"

run_answer 'proj' 'x'
expect_exit 2 "non numeric rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "non numeric rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: build-static.sh DIR N' "non numeric rejected: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'blocker\n' > blocker )
run_answer 'blocker' '5'
expect_exit 1 "plain file as directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "plain file as directory: stdout is exactly as specified"
expect_stderr_contains 'build-static.sh: cannot create: blocker' "plain file as directory: stderr explains the problem"

run_answer 'proj'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: build-static.sh DIR N' "usage: stderr explains the problem"

finish
