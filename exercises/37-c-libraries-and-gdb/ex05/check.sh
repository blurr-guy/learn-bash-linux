#!/usr/bin/env bash
# Checker for 37-c-libraries-and-gdb/ex05 — Versioned shared library
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf proj )
run_answer 'proj' '1'
expect_exit 0 "version one builds and records metadata: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
major=1 magic=43

UBL_OUT
)" "version one builds and records metadata: stdout is exactly as specified"
expect_stderr_empty "version one builds and records metadata: nothing is written to stderr"
expect_file_exists 'proj/include/calc.h' "version one builds and records metadata: proj/include/calc.h was created"
expect_file_exists 'proj/calc.c' "version one builds and records metadata: proj/calc.c was created"
expect_file_exists 'proj/main.c' "version one builds and records metadata: proj/main.c was created"
expect_file_exists 'proj/lib/libcalc.so.1' "version one builds and records metadata: proj/lib/libcalc.so.1 was created"
expect_file_exists 'proj/lib/libcalc.so' "version one builds and records metadata: proj/lib/libcalc.so was created"
expect_file_exists 'proj/build/calc.o' "version one builds and records metadata: proj/build/calc.o was created"
expect_file_exists 'proj/app' "version one builds and records metadata: proj/app was created"
if run_in_scratch bash -c 'cd proj && readelf -d lib/libcalc.so.1 | grep -q "SONAME.*libcalc.so.1"'; then pass 'library soname is libcalc.so.1'; else fail 'library soname is libcalc.so.1'; fi
if run_in_scratch bash -c 'cd proj && readelf -d app | grep -q "NEEDED.*libcalc.so.1"'; then pass 'app needs libcalc.so.1'; else fail 'app needs libcalc.so.1'; fi
if run_in_scratch test -L proj/lib/libcalc.so; then pass 'libcalc.so is a symlink'; else fail 'libcalc.so is a symlink'; fi

( cd "$CHECK_SCRATCH" && rm -rf proj )
run_answer 'proj' '2'
expect_exit 0 "version two: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
major=2 magic=44

UBL_OUT
)" "version two: stdout is exactly as specified"
expect_stderr_empty "version two: nothing is written to stderr"
expect_file_exists 'proj/lib/libcalc.so.2' "version two: proj/lib/libcalc.so.2 was created"
expect_file_exists 'proj/lib/libcalc.so' "version two: proj/lib/libcalc.so was created"
expect_file_exists 'proj/app' "version two: proj/app was created"

( cd "$CHECK_SCRATCH" && rm -rf proj )
run_answer 'proj' '03'
expect_exit 0 "leading zero major canonical: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
major=3 magic=45

UBL_OUT
)" "leading zero major canonical: stdout is exactly as specified"
expect_stderr_empty "leading zero major canonical: nothing is written to stderr"
expect_file_exists 'proj/lib/libcalc.so.3' "leading zero major canonical: proj/lib/libcalc.so.3 was created"
expect_file_exists 'proj/lib/libcalc.so' "leading zero major canonical: proj/lib/libcalc.so was created"
expect_file_exists 'proj/app' "leading zero major canonical: proj/app was created"

run_answer 'proj' '0'
expect_exit 2 "zero major rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "zero major rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: shared-version.sh DIR MAJOR' "zero major rejected: stderr explains the problem"

run_answer 'proj' '10'
expect_exit 2 "two digits rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "two digits rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: shared-version.sh DIR MAJOR' "two digits rejected: stderr explains the problem"

run_answer 'proj' 'a'
expect_exit 2 "letter rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "letter rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: shared-version.sh DIR MAJOR' "letter rejected: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'blocker\n' > blocker )
run_answer 'blocker' '1'
expect_exit 1 "plain file as directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "plain file as directory: stdout is exactly as specified"
expect_stderr_contains 'shared-version.sh: cannot create: blocker' "plain file as directory: stderr explains the problem"

run_answer 'proj'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: shared-version.sh DIR MAJOR' "usage: stderr explains the problem"

finish
