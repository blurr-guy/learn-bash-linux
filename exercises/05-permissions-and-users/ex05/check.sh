#!/usr/bin/env bash
# Checker for 05-permissions-and-users/ex05 — Repair insecure permissions
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

check_mode() {
  local path="$1" want="$2" got
  got="$(run_in_scratch stat -c '%a' "$path" 2>/dev/null || true)"
  if [ "$got" = "$want" ]; then
    pass "$path has final mode $want"
  else
    fail "$path has final mode '${got:-missing}' instead of $want"
  fi
}

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_matches_expected "the repair report matches the required lines and order"

check_mode sweep/public.txt 664
check_mode sweep/team.txt 664
check_mode sweep/private.txt 600
check_mode sweep/tool 755
check_mode sweep/old-tool 755
check_mode sweep/dropbox 1777

finish
