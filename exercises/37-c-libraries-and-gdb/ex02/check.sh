#!/usr/bin/env bash
# Checker for 37-c-libraries-and-gdb/ex02 — Shared library builder
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf proj )
run_answer 'proj' '5'
expect_exit 0 "shared library square: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
square=25

UBL_OUT
)" "shared library square: stdout is exactly as specified"
expect_stderr_empty "shared library square: nothing is written to stderr"
expect_file_exists 'proj/include/calc.h' "shared library square: proj/include/calc.h was created"
expect_file_exists 'proj/calc.c' "shared library square: proj/calc.c was created"
expect_file_exists 'proj/main.c' "shared library square: proj/main.c was created"
expect_file_exists 'proj/lib/libcalc.so.1' "shared library square: proj/lib/libcalc.so.1 was created"
expect_file_exists 'proj/lib/libcalc.so' "shared library square: proj/lib/libcalc.so was created"
expect_file_exists 'proj/build/calc.o' "shared library square: proj/build/calc.o was created"
expect_file_exists 'proj/build/main.o' "shared library square: proj/build/main.o was created"
expect_file_exists 'proj/app' "shared library square: proj/app was created"
if run_in_scratch bash -c 'cd proj && readelf -d lib/libcalc.so.1 | grep -q "SONAME.*libcalc.so.1"'; then pass 'library records soname libcalc.so.1'; else fail 'library records soname libcalc.so.1'; fi
if run_in_scratch bash -c 'cd proj && readelf -d app | grep -q "NEEDED.*libcalc.so.1"'; then pass 'app needs libcalc.so.1'; else fail 'app needs libcalc.so.1'; fi
if run_in_scratch test -L proj/lib/libcalc.so; then pass 'development symlink exists'; else fail 'development symlink exists'; fi

( cd "$CHECK_SCRATCH" && rm -rf proj )
run_answer 'proj' '0'
expect_exit 0 "zero square: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
square=0

UBL_OUT
)" "zero square: stdout is exactly as specified"
expect_stderr_empty "zero square: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf proj )
run_answer 'proj' '0123'
expect_exit 0 "leading zeros accepted: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
square=15129

UBL_OUT
)" "leading zeros accepted: stdout is exactly as specified"
expect_stderr_empty "leading zeros accepted: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf proj )
run_answer 'proj' '1000'
expect_exit 0 "upper boundary: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
square=1000000

UBL_OUT
)" "upper boundary: stdout is exactly as specified"
expect_stderr_empty "upper boundary: nothing is written to stderr"

run_answer 'proj' '1001'
expect_exit 2 "too large rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "too large rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: build-shared.sh DIR N' "too large rejected: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'blocker\n' > blocker )
run_answer 'blocker' '5'
expect_exit 1 "plain file as directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "plain file as directory: stdout is exactly as specified"
expect_stderr_contains 'build-shared.sh: cannot create: blocker' "plain file as directory: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: build-shared.sh DIR N' "usage: stderr explains the problem"

finish
