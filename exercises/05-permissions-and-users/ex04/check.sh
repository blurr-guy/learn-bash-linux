#!/usr/bin/env bash
# Checker for 05-permissions-and-users/ex04 — Audit a tree with find -perm
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

check_mode() {
  local path="$1" want="$2" got
  got="$(run_in_scratch stat -c '%a' "$path" 2>/dev/null || true)"
  if [ "$got" = "$want" ]; then
    pass "$path has mode $want"
  else
    fail "$path has mode '${got:-missing}' instead of $want"
  fi
}

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_matches_expected "the audit report has the expected two sections and sorted paths"

check_mode audit/notes.txt 644
check_mode audit/open.txt 666
check_mode audit/secret.txt 600
check_mode audit/helper 4755
check_mode audit/runner 2755
check_mode audit/shared 1777
check_mode audit/plain 755

finish
