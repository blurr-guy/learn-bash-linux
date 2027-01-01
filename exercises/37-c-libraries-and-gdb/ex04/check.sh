#!/usr/bin/env bash
# Checker for 37-c-libraries-and-gdb/ex04 — Static library project with Makefile
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf proj )
run_answer 'proj'
expect_exit 0 "library project builds and runs: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=6 sum=108 max=42

UBL_OUT
)" "library project builds and runs: stdout is exactly as specified"
expect_stderr_empty "library project builds and runs: nothing is written to stderr"
expect_file_exists 'proj/Makefile' "library project builds and runs: proj/Makefile was created"
expect_file_contains 'proj/Makefile' '-Wall -Wextra -Werror' "library project builds and runs: proj/Makefile contains -Wall -Wextra -Werror"
expect_file_contains 'proj/Makefile' 'ARFLAGS := rcs' "library project builds and runs: proj/Makefile contains ARFLAGS := rcs"
expect_file_contains 'proj/Makefile' 'build/%.o: src/%.c include/report.h' "library project builds and runs: proj/Makefile contains build/%.o: src/%.c include/report.h"
expect_file_contains 'proj/Makefile' '-Iinclude' "library project builds and runs: proj/Makefile contains -Iinclude"
expect_file_contains 'proj/Makefile' '-Llib -lreport' "library project builds and runs: proj/Makefile contains -Llib -lreport"
expect_file_contains 'proj/Makefile' 'clean:' "library project builds and runs: proj/Makefile contains clean:"
expect_file_contains 'proj/Makefile' '.PHONY: all clean' "library project builds and runs: proj/Makefile contains .PHONY: all clean"
expect_file_exists 'proj/include/report.h' "library project builds and runs: proj/include/report.h was created"
expect_file_exists 'proj/src/report.c' "library project builds and runs: proj/src/report.c was created"
expect_file_exists 'proj/src/main.c' "library project builds and runs: proj/src/main.c was created"
expect_file_exists 'proj/Makefile' "library project builds and runs: proj/Makefile was created"
expect_file_exists 'proj/build/report.o' "library project builds and runs: proj/build/report.o was created"
expect_file_exists 'proj/build/main.o' "library project builds and runs: proj/build/main.o was created"
expect_file_exists 'proj/lib/libreport.a' "library project builds and runs: proj/lib/libreport.a was created"
expect_file_exists 'proj/app' "library project builds and runs: proj/app was created"
if run_in_scratch bash -c 'cd proj && ar t lib/libreport.a | grep -qx "report.o"'; then pass 'static archive contains report.o'; else fail 'static archive contains report.o'; fi
if run_in_scratch bash -c 'cd proj && nm -g --defined-only lib/libreport.a | grep -q "T report_sum"'; then pass 'archive exports report_sum'; else fail 'archive exports report_sum'; fi
if run_in_scratch bash -c 'cd proj && nm -g --defined-only lib/libreport.a | grep -q "T report_max"'; then pass 'archive exports report_max'; else fail 'archive exports report_max'; fi
run_in_scratch make -s -C proj clean
expect_file_missing proj/app 'clean removes app'
expect_file_missing proj/lib/libreport.a 'clean removes archive'
expect_file_missing proj/build/report.o 'clean removes report.o'
expect_file_missing proj/build/main.o 'clean removes main.o'
expect_file_exists proj/src/report.c 'clean preserves sources'
run_in_scratch make -s -C proj
expect_file_exists proj/app 'make rebuilds app after clean'

( cd "$CHECK_SCRATCH" && printf 'blocker\n' > blocker )
run_answer 'blocker'
expect_exit 1 "directory is a file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "directory is a file: stdout is exactly as specified"
expect_stderr_contains 'library-project.sh: cannot create: blocker' "directory is a file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "missing argument: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing argument: stdout is exactly as specified"
expect_stderr_contains 'usage: library-project.sh DIR' "missing argument: stderr explains the problem"

run_answer ''
expect_exit 2 "empty argument: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty argument: stdout is exactly as specified"
expect_stderr_contains 'usage: library-project.sh DIR' "empty argument: stderr explains the problem"

finish
