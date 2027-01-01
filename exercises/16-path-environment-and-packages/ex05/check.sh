#!/usr/bin/env bash
# Checker for 16-path-environment-and-packages/ex05 — Installed package report from dpkg list
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'Desired=Unknown/Install/Remove\n| Status=Not/Inst/Conf-files\n||/ Name Version Architecture Description\nii  jq 1.7.1-1 amd64 JSON tool\nrc  old 1.0 amd64 removed config\nii  curl 8.5.0-1 amd64 transfer\nun  ghost 2.0 amd64 not installed\nii  bash 5.2-1 amd64 shell\n' > pkg.txt )
run_answer 'pkg.txt'
expect_exit 0 "filter and sort: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
bash=5.2-1
curl=8.5.0-1
jq=1.7.1-1
installed=3

UBL_OUT
)" "filter and sort: stdout is exactly as specified"
expect_stderr_empty "filter and sort: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'rc old 1.0 amd64 removed\n\n' > none.txt )
run_answer 'none.txt'
expect_exit 0 "none installed: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
installed=0

UBL_OUT
)" "none installed: stdout is exactly as specified"
expect_stderr_empty "none installed: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '' > empty.txt )
run_answer 'empty.txt'
expect_exit 0 "empty file: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
installed=0

UBL_OUT
)" "empty file: stdout is exactly as specified"
expect_stderr_empty "empty file: nothing is written to stderr"

run_answer 'ghost.txt'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'dpkg-report.sh: cannot read: ghost.txt' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: dpkg-report.sh FILE' "usage: stderr explains the problem"

finish
