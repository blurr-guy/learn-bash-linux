#!/usr/bin/env bash
# Checker for 17-scheduling-and-boot/ex02 — Generate a crontab from plain-English specs
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

printf 'daily 02:15 /usr/local/bin/backup.sh\nweekly mon 09:30 /usr/local/bin/weekly-report.sh\nevery 10 minutes /usr/local/bin/health-check.sh\nmonthly 00:00 /usr/local/bin/monthly-invoice.sh\n' \
  >"$CHECK_SCRATCH/specs.txt"

run_answer specs.txt
expect_exit 0 "script exits with status 0 on a valid spec file"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 4 "one crontab line is printed per spec line"
expect_stdout_eq \
$'15 2 * * * /usr/local/bin/backup.sh\n30 9 * * 1 /usr/local/bin/weekly-report.sh\n*/10 * * * * /usr/local/bin/health-check.sh\n0 0 1 * * /usr/local/bin/monthly-invoice.sh' \
  "all four schedule forms are translated correctly"

printf 'weekly sun 00:05 /usr/local/bin/sunday-report.sh --full\nevery 15 minutes /usr/local/bin/poll.sh --quiet\nmonthly 23:59 /usr/local/bin/close-books.sh\n' \
  >"$CHECK_SCRATCH/specs2.txt"

run_answer specs2.txt
expect_exit 0 "script handles Sunday, a 15-minute interval and 23:59"
expect_stderr_empty "second run writes nothing to standard error"
expect_stdout_eq \
$'5 0 * * 0 /usr/local/bin/sunday-report.sh --full\n*/15 * * * * /usr/local/bin/poll.sh --quiet\n59 23 1 * * /usr/local/bin/close-books.sh' \
  "Sunday maps to 0, leading zeros are dropped and command arguments are preserved"

finish
