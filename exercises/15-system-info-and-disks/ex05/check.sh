#!/usr/bin/env bash
# Checker for 15-system-info-and-disks/ex05 — Disk device report from lsblk rows
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@" <<'UBL_IN'
# lab storage
sda 20G disk
sda1 20G part
# skip
sr0 1024M rom
nvme0n1 512G disk
UBL_IN
expect_exit 0 "mixed devices and comments: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
disk sda 20G
disk nvme0n1 512G
disks=2

UBL_OUT
)" "mixed devices and comments: stdout is exactly as specified"
expect_stderr_empty "mixed devices and comments: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
sda1 20G part
UBL_IN
expect_exit 0 "no disks: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
disks=0

UBL_OUT
)" "no disks: stdout is exactly as specified"
expect_stderr_empty "no disks: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
sda 20G disk
broken line
UBL_IN
expect_exit 1 "malformed row no stdout: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "malformed row no stdout: stdout is exactly as specified"
expect_stderr_contains 'bad line 2: broken line' "malformed row no stdout: stderr explains the problem"

run_answer 'x'
expect_exit 2 "arguments rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "arguments rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: lsblk-disks.sh' "arguments rejected: stderr explains the problem"

finish
