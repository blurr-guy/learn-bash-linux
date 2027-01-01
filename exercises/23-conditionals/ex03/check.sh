#!/usr/bin/env bash
# Checker for 23-conditionals/ex03 — File kind classifier
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && mkdir -p exampledir && printf 'x\n' > sample.txt && ln -sf sample.txt goodlink && ln -sf nowhere.txt badlink )
run_answer 'goodlink' 'badlink' 'exampledir' 'sample.txt' 'nowhere'
expect_exit 0 "regular dir link and missing: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
goodlink: link
badlink: link
exampledir: dir
sample.txt: file
nowhere: missing

UBL_OUT
)" "regular dir link and missing: stdout is exactly as specified"
expect_stderr_empty "regular dir link and missing: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'hi\n' > 'my file.txt' )
run_answer 'my file.txt'
expect_exit 0 "path with spaces: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
my file.txt: file

UBL_OUT
)" "path with spaces: stdout is exactly as specified"
expect_stderr_empty "path with spaces: nothing is written to stderr"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: kind.sh PATH...' "usage: stderr explains the problem"

finish
