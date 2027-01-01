#!/usr/bin/env bash
# Checker for 05-permissions-and-users/ex02 — Decode a mode string
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer -rwxr-xr--
expect_exit 0 "rwxr-xr-- is accepted"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_eq "754" "-rwxr-xr-- decodes to 754"

run_answer drwx------
expect_exit 0 "a directory mode is accepted"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_eq "700" "drwx------ decodes to 700"

run_answer -rw-r--r--
expect_stdout_eq "644" "-rw-r--r-- decodes to 644"

run_answer -r-xr-x---
expect_stdout_eq "550" "-r-xr-x--- decodes to 550"

run_answer d-wx--x--x
expect_stdout_eq "311" "d-wx--x--x decodes to 311"

run_answer -rw-------
expect_stdout_eq "600" "-rw------- decodes to 600"

finish
