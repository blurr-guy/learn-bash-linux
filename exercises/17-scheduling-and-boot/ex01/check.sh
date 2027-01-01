#!/usr/bin/env bash
# Checker for 17-scheduling-and-boot/ex01 — Read a crontab line by line
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

printf '# nightly backup\n15 2 * * * /usr/local/bin/backup.sh\n\n30 9 * * 1 /usr/local/bin/weekly-report.sh --quiet\n' \
  >"$CHECK_SCRATCH/jobs.txt"

run_answer jobs.txt
expect_exit 0 "script exits with status 0 on a valid crontab"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 2 "comments and blank lines are skipped (two job lines)"
expect_stdout_eq \
$'minute=15 hour=2 day=* month=* weekday=* command=/usr/local/bin/backup.sh\nminute=30 hour=9 day=* month=* weekday=1 command=/usr/local/bin/weekly-report.sh --quiet' \
  "each job is printed with all five fields labelled and the full command"

printf '# header\n   # indented comment\n\n0 0 1 * *   /usr/local/bin/monthly.sh --dry-run\n*/10 * * * * /usr/local/bin/check.sh\n' \
  >"$CHECK_SCRATCH/jobs2.txt"

run_answer jobs2.txt
expect_exit 0 "script handles an indented comment and repeated spaces"
expect_stderr_empty "second run writes nothing to standard error"
expect_stdout_eq \
$'minute=0 hour=0 day=1 month=* weekday=* command=/usr/local/bin/monthly.sh --dry-run\nminute=*/10 hour=* day=* month=* weekday=* command=/usr/local/bin/check.sh' \
  "the monthly job and the step schedule are parsed correctly"

finish
