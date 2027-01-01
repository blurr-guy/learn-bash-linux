#!/usr/bin/env bash
# Checker for 20-variables-and-expansion/ex05 — Parse a key=value configuration file
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf '# config\n  # indented comment\n\n  host = 192.0.2.10  \nport=8080\n  url = https://example.com/a=b \nempty=\n' > app.cfg )
run_answer 'app.cfg'
expect_exit 0 "comments blanks and trimming: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
host=192.0.2.10
port=8080
url=https://example.com/a=b
empty=
count=4

UBL_OUT
)" "comments blanks and trimming: stdout is exactly as specified"
expect_stderr_empty "comments blanks and trimming: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '# only comment\n\n' > comments.cfg )
run_answer 'comments.cfg'
expect_exit 0 "no assignments: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=0

UBL_OUT
)" "no assignments: stdout is exactly as specified"
expect_stderr_empty "no assignments: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'good=1\n1bad=2\n' > badkey.cfg )
run_answer 'badkey.cfg'
expect_exit 1 "bad key aborts before output: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad key aborts before output: stdout is exactly as specified"
expect_stderr_contains 'load-config.sh: bad line 2: 1bad=2' "bad key aborts before output: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'good=1\nnoequals\n' > badline.cfg )
run_answer 'badline.cfg'
expect_exit 1 "line without equals: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "line without equals: stdout is exactly as specified"
expect_stderr_contains 'load-config.sh: bad line 2: noequals' "line without equals: stderr explains the problem"

run_answer 'ghost.cfg'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'load-config.sh: cannot read: ghost.cfg' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: load-config.sh FILE' "usage: stderr explains the problem"

finish
