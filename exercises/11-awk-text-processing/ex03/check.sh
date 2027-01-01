#!/usr/bin/env bash
# Checker for 11-awk-text-processing/ex03 — Region sales summary with grand total
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 5 "output has four region lines plus a TOTAL line"
expect_stdout_matches_expected "each region and the TOTAL show correct revenue and units in fixed order"
finish
