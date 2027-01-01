#!/usr/bin/env bash
# Checker for 10-sed-stream-editor/ex02 — Strip comments and trailing spaces
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'alpha  \n  # only comment\nbeta#tail\n   \n# full\ngamma\t\n' > notes.txt )
run_answer 'notes.txt'
expect_exit 0 "comments blanks and trailing spaces: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
alpha
beta
gamma

UBL_OUT
)" "comments blanks and trailing spaces: stdout is exactly as specified"
expect_stderr_empty "comments blanks and trailing spaces: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '# a\n   \n# b\n' > empty.txt )
run_answer 'empty.txt'
expect_exit 0 "nothing left: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "nothing left: stdout is exactly as specified"
expect_stderr_empty "nothing left: nothing is written to stderr"

run_answer 'nope.txt'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'cannot read: nope.txt' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: clean-lines.sh FILE' "usage: stderr explains the problem"

finish
