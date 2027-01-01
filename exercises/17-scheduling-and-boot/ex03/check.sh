#!/usr/bin/env bash
# Checker for 17-scheduling-and-boot/ex03 — Audit a crontab for trouble
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

printf '%s\n' \
  '# nightly jobs' \
  '15 2 * * * /usr/local/bin/backup.sh' \
  'MAILTO=admin@example.com' \
  '61 2 * * * /usr/local/bin/broken.sh' \
  '*/0 * * * * /usr/local/bin/zero.sh' \
  '0 6 * * * /usr/bin/logger "date=%F"' \
  '0 6 * * * /usr/bin/logger "date=\%F"' \
  '' \
  '5 5 * * *' \
  '0 24 * * * /usr/local/bin/noon.sh' \
  >"$CHECK_SCRATCH/bad.cron"

run_answer bad.cron
expect_exit 0 "script exits with status 0 even when problems are found"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 5 "exactly five problems are reported"
expect_stdout_eq \
$'4: bad-minute\n5: bad-minute\n6: unescaped-percent\n9: too-few-fields\n10: bad-hour' \
  "bad-minute, unescaped-percent, too-few-fields and bad-hour are reported with original line numbers"

printf '%s\n' \
  'SHELL=/bin/bash' \
  'PATH=/usr/local/bin:/usr/bin:/bin' \
  '  # indented comment' \
  '' \
  '*/15 * * * * /usr/local/bin/poll.sh' \
  '0 0 1 * * /usr/local/bin/invoice.sh 100\%' \
  '30 9 * * 1 /usr/local/bin/report.sh' \
  >"$CHECK_SCRATCH/good.cron"

run_answer good.cron
expect_exit 0 "script exits with status 0 on a clean crontab"
expect_stderr_empty "clean crontab run writes nothing to standard error"
expect_stdout_eq '' "clean crontab (including an escaped percent) produces no output"

finish
