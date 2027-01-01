#!/usr/bin/env bash
# Checker for 17-scheduling-and-boot/ex04 — Mock systemd unit parser
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

printf '%s\n' \
  '[Unit]' \
  'Description=Nightly backup' \
  'After=network.target' \
  '' \
  '[Service]' \
  'Type=oneshot' \
  'ExecStart=/usr/local/bin/backup.sh' \
  '' \
  '[Install]' \
  'WantedBy=multi-user.target' \
  >"$CHECK_SCRATCH/good.service"

run_answer good.service
expect_exit 0 "complete unit exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_eq \
$'description=Nightly backup\nexec_start=/usr/local/bin/backup.sh\nwanted_by=multi-user.target' \
  "all three directives are extracted from their sections"

printf '%s\n' \
  '# broken unit' \
  '[Unit]' \
  'Description=Broken service' \
  'ExecStart=/wrong/place.sh' \
  '' \
  '[Service]' \
  'Type=oneshot' \
  '; ExecStart is commented out' \
  '' \
  '[Install]' \
  'WantedBy=multi-user.target' \
  >"$CHECK_SCRATCH/bad.service"

run_answer bad.service
expect_exit 1 "unit missing ExecStart exits with status 1"
expect_stderr_empty "missing directive writes nothing to standard error"
expect_stdout_eq \
$'description=Broken service\nexec_start=\nwanted_by=multi-user.target' \
  "ExecStart in [Unit] is ignored and the missing value prints as empty"

printf '%s\n' \
  '[Unit]' \
  'Description=Spaced service' \
  'After=network.target' \
  '' \
  '[Service]' \
  'Type=oneshot' \
  'ExecStart=/usr/local/bin/job.sh --flag value' \
  '' \
  '[X-Custom]' \
  'Description=not this one' \
  '' \
  '[Install]' \
  'WantedBy=timers.target' \
  >"$CHECK_SCRATCH/extra.service"

run_answer extra.service
expect_exit 0 "unit with an extra section and arguments in ExecStart exits 0"
expect_stderr_empty "third run writes nothing to standard error"
expect_stdout_eq \
$'description=Spaced service\nexec_start=/usr/local/bin/job.sh --flag value\nwanted_by=timers.target' \
  "only the correct sections are used and spaces in values are preserved"

finish
