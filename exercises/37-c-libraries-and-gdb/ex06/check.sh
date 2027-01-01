#!/usr/bin/env bash
# Checker for 37-c-libraries-and-gdb/ex06 — Dual static and shared build
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf proj )
run_answer 'proj'
expect_exit 0 "both variants build and run with correct metadata: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
static=36
shared=36

UBL_OUT
)" "both variants build and run with correct metadata: stdout is exactly as specified"
expect_stderr_empty "both variants build and run with correct metadata: nothing is written to stderr"
expect_file_exists 'proj/api.h' "both variants build and run with correct metadata: proj/api.h was created"
expect_file_exists 'proj/api.c' "both variants build and run with correct metadata: proj/api.c was created"
expect_file_exists 'proj/main.c' "both variants build and run with correct metadata: proj/main.c was created"
expect_file_exists 'proj/build/api.o' "both variants build and run with correct metadata: proj/build/api.o was created"
expect_file_exists 'proj/build/api.pic.o' "both variants build and run with correct metadata: proj/build/api.pic.o was created"
expect_file_exists 'proj/build/main_static.o' "both variants build and run with correct metadata: proj/build/main_static.o was created"
expect_file_exists 'proj/build/main_shared.o' "both variants build and run with correct metadata: proj/build/main_shared.o was created"
expect_file_exists 'proj/lib/libapi.a' "both variants build and run with correct metadata: proj/lib/libapi.a was created"
expect_file_exists 'proj/lib/libapi.so.1' "both variants build and run with correct metadata: proj/lib/libapi.so.1 was created"
expect_file_exists 'proj/lib/libapi.so' "both variants build and run with correct metadata: proj/lib/libapi.so was created"
expect_file_exists 'proj/app-static' "both variants build and run with correct metadata: proj/app-static was created"
expect_file_exists 'proj/app-shared' "both variants build and run with correct metadata: proj/app-shared was created"
if run_in_scratch bash -c 'cd proj && readelf -d app-static | grep -q "NEEDED.*libapi"'; then fail 'static executable has no runtime libapi dependency'; else pass 'static executable has no runtime libapi dependency'; fi
if run_in_scratch bash -c 'cd proj && readelf -d app-shared | grep -q "NEEDED.*libapi.so.1"'; then pass 'shared executable needs libapi.so.1'; else fail 'shared executable needs libapi.so.1'; fi
if run_in_scratch bash -c 'cd proj && readelf -d lib/libapi.so.1 | grep -q "SONAME.*libapi.so.1"'; then pass 'shared library SONAME is libapi.so.1'; else fail 'shared library SONAME is libapi.so.1'; fi
if run_in_scratch bash -c 'cd proj && ar t lib/libapi.a | grep -qx "api.o"'; then pass 'static archive contains api.o'; else fail 'static archive contains api.o'; fi

( cd "$CHECK_SCRATCH" && printf 'blocker\n' > blocker )
run_answer 'blocker'
expect_exit 1 "plain file as directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "plain file as directory: stdout is exactly as specified"
expect_stderr_contains 'dual-link.sh: cannot create: blocker' "plain file as directory: stderr explains the problem"

run_answer "$@"
expect_exit 2 "missing argument: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing argument: stdout is exactly as specified"
expect_stderr_contains 'usage: dual-link.sh DIR' "missing argument: stderr explains the problem"

run_answer ''
expect_exit 2 "empty argument: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty argument: stdout is exactly as specified"
expect_stderr_contains 'usage: dual-link.sh DIR' "empty argument: stderr explains the problem"

finish
