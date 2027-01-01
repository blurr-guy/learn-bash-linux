#!/usr/bin/env bash
# Checker for 17-scheduling-and-boot/ex05 — When will it run next?
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "15 2 * * *" "2026-12-19 01:00"
expect_exit 0 "daily schedule exits with status 0"
expect_stderr_empty "daily schedule writes nothing to standard error"
expect_stdout_eq \
$'2026-12-19 02:15\n2026-12-20 02:15\n2026-12-21 02:15' \
  "daily 02:15 from 01:00 gives today, tomorrow and the day after"

run_answer "30 9 * * 1" "2026-12-19 12:00"
expect_exit 0 "weekly schedule exits with status 0"
expect_stderr_empty "weekly schedule writes nothing to standard error"
expect_stdout_eq \
$'2026-12-21 09:30\n2026-12-28 09:30\n2027-01-04 09:30' \
  "Monday 09:30 from a Saturday reference gives the next three Mondays"

run_answer "*/10 * * * *" "2026-12-19 10:03"
expect_exit 0 "step schedule exits with status 0"
expect_stderr_empty "step schedule writes nothing to standard error"
expect_stdout_eq \
$'2026-12-19 10:10\n2026-12-19 10:20\n2026-12-19 10:30' \
  "every 10 minutes from 10:03 gives 10:10, 10:20 and 10:30"

run_answer "15 2 * * *" "2026-12-19 02:15"
expect_exit 0 "exact-boundary reference exits with status 0"
expect_stderr_empty "exact-boundary reference writes nothing to standard error"
expect_stdout_eq \
$'2026-12-20 02:15\n2026-12-21 02:15\n2026-12-22 02:15' \
  "a run exactly at the reference time is skipped (strictly after)"

run_answer "0 8 * * 7" "2026-12-19 10:00"
expect_exit 0 "weekday 7 (Sunday) exits with status 0"
expect_stderr_empty "weekday 7 run writes nothing to standard error"
expect_stdout_eq \
$'2026-12-20 08:00\n2026-12-27 08:00\n2027-01-03 08:00' \
  "weekday 7 is treated as Sunday and the next Sunday 08:00 is found"

run_answer "0 0 1 * *" "2026-12-19 10:00"
expect_exit_nonzero "an unsupported monthly expression fails with non-zero status"
expect_stdout_eq '' "an unsupported expression prints nothing on standard output"

finish
