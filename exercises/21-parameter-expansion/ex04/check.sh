#!/usr/bin/env bash
# Checker for 21-parameter-expansion/ex04 — Detailed path information
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '/var/log/app.tar.gz'
expect_exit 0 "archive with two extensions: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
dir=/var/log base=app.tar.gz stem=app.tar ext=gz upper=APP.TAR.GZ short=app.tar. len=10

UBL_OUT
)" "archive with two extensions: stdout is exactly as specified"
expect_stderr_empty "archive with two extensions: nothing is written to stderr"

run_answer '.bashrc' 'cfg/.env.local'
expect_exit 0 "hidden file and dotted hidden file: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
dir=. base=.bashrc stem=.bashrc ext= upper=.BASHRC short=.bashrc len=7
dir=cfg base=.env.local stem=.env ext=local upper=.ENV.LOCAL short=.env.loc len=10

UBL_OUT
)" "hidden file and dotted hidden file: stdout is exactly as specified"
expect_stderr_empty "hidden file and dotted hidden file: nothing is written to stderr"

run_answer 'README' 'dir/name.'
expect_exit 0 "no extension and trailing dot: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
dir=. base=README stem=README ext= upper=README short=README len=6
dir=dir base=name. stem=name. ext= upper=NAME. short=name. len=5

UBL_OUT
)" "no extension and trailing dot: stdout is exactly as specified"
expect_stderr_empty "no extension and trailing dot: nothing is written to stderr"

run_answer 'ok.txt' ''
expect_exit 2 "empty argument checked before output: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty argument checked before output: stdout is exactly as specified"
expect_stderr_contains 'path-info.sh: empty path' "empty argument checked before output: stderr explains the problem"

run_answer "$@"
expect_exit 2 "no arguments: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "no arguments: stdout is exactly as specified"
expect_stderr_contains 'usage: path-info.sh PATH...' "no arguments: stderr explains the problem"

finish
