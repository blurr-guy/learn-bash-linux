#!/usr/bin/env bash
# Checker for 17-scheduling-and-boot/ex06 — Build a safe-cron installer
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

printf '%s\n' \
  '# candidate jobs' \
  'SHELL=/bin/bash' \
  'PATH=/usr/local/bin:/usr/bin:/bin' \
  '15 2 * * * /usr/local/bin/backup.sh' \
  'badcmd 2 * * * /usr/local/bin/x.sh' \
  '0 6 * * * /usr/bin/logger "date=%F"' \
  '30 9 * * 1 relative/tool.sh --flag' \
  '61 2 * * * /usr/local/bin/broken.sh' \
  '*/10 * * * * /usr/local/bin/health-check.sh' \
  '5 5 * * *' \
  >"$CHECK_SCRATCH/candidates.txt"

run_answer candidates.txt safe1.cron
expect_exit 1 "mixed candidate file exits with status 1"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_eq \
$'5: bad-minute\n7: command-not-absolute\n8: bad-minute\n10: too-few-fields' \
  "every rejected job is reported with its original line number and reason"
expect_file_exists safe1.cron "safe1.cron is created"
expect_file_eq safe1.cron \
$'SHELL=/bin/bash\nPATH=/usr/local/bin:/usr/bin:/bin\n15 2 * * * /usr/local/bin/backup.sh\n0 6 * * * /usr/bin/logger "date=\\%F"\n*/10 * * * * /usr/local/bin/health-check.sh' \
  "accepted jobs are normalized, the percent sign is escaped, and assignments are copied"

printf '%s\n' \
  'SHELL=/bin/bash' \
  '   # spaced comment' \
  '0   4 * * *   /usr/local/bin/cleanup.sh --yes' \
  '30 9 * * 1 /usr/local/bin/report.sh' \
  >"$CHECK_SCRATCH/clean.txt"

run_answer clean.txt safe2.cron
expect_exit 0 "clean candidate file exits with status 0"
expect_stderr_empty "clean candidate run writes nothing to standard error"
expect_stdout_eq '' "clean candidate file produces no report lines"
expect_file_eq safe2.cron \
$'SHELL=/bin/bash\n0 4 * * * /usr/local/bin/cleanup.sh --yes\n30 9 * * 1 /usr/local/bin/report.sh' \
  "extra spaces are collapsed and comments are dropped in the output"

printf '%s\n' \
  '* * * * * relative.sh' \
  'nonsense' \
  >"$CHECK_SCRATCH/allbad.txt"

run_answer allbad.txt safe3.cron
expect_exit 1 "file with no valid jobs exits with status 1"
expect_stderr_empty "all-bad run writes nothing to standard error"
expect_stdout_eq \
$'1: command-not-absolute\n2: too-few-fields' \
  "both bad jobs are reported in input order"
expect_file_exists safe3.cron "safe3.cron is created even when nothing qualifies"
expect_file_eq safe3.cron '' "safe3.cron is empty when nothing qualifies"

finish
