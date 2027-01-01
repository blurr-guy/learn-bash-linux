#!/usr/bin/env bash
# Checker for 16-path-environment-and-packages/ex06 — Prepend a directory to PATH safely
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '/usr/bin:/opt/tools:/bin:/opt/tools' '/opt//tools/'
expect_exit 0 "normalize and dedupe: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
PATH=/opt/tools:/usr/bin:/bin

UBL_OUT
)" "normalize and dedupe: stdout is exactly as specified"
expect_stderr_empty "normalize and dedupe: nothing is written to stderr"

run_answer ':/usr/bin::/bin:' '/opt/tools'
expect_exit 0 "empty entries removed: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
PATH=/opt/tools:/usr/bin:/bin

UBL_OUT
)" "empty entries removed: stdout is exactly as specified"
expect_stderr_empty "empty entries removed: nothing is written to stderr"

run_answer '' '///'
expect_exit 0 "empty base and root: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
PATH=/

UBL_OUT
)" "empty base and root: stdout is exactly as specified"
expect_stderr_empty "empty base and root: nothing is written to stderr"

run_answer '/usr/bin:/my tools' '/my tools/'
expect_exit 0 "space containing dir: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
PATH=/my tools:/usr/bin

UBL_OUT
)" "space containing dir: stdout is exactly as specified"
expect_stderr_empty "space containing dir: nothing is written to stderr"

run_answer '/usr/bin' '/a:b'
expect_exit 2 "colon rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "colon rejected: stdout is exactly as specified"
expect_stderr_contains 'prepend-path.sh: invalid DIR' "colon rejected: stderr explains the problem"

run_answer '/usr/bin' ''
expect_exit 2 "empty dir rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty dir rejected: stdout is exactly as specified"
expect_stderr_contains 'prepend-path.sh: invalid DIR' "empty dir rejected: stderr explains the problem"

run_answer '/usr/bin'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: prepend-path.sh BASEPATH DIR' "usage: stderr explains the problem"

finish
