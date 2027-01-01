#!/usr/bin/env bash
# Checker for 05-permissions-and-users/ex01 — Set three modes and prove them
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_matches_expected "the three modes are printed in the required order"
expect_file_eq "secret.txt" "classified" "secret.txt contains 'classified'"
expect_file_eq "team.txt" "shared with the team" "team.txt contains the shared text"
expect_file_eq "run.sh" $'#!/usr/bin/env bash\necho ok' "run.sh contains the shebang and echo line"

mode="$(run_in_scratch stat -c '%a' secret.txt 2>/dev/null || true)"
if [ "$mode" = "600" ]; then
  pass "secret.txt really has mode 600"
else
  fail "secret.txt has mode '${mode:-missing}' instead of 600"
fi

mode="$(run_in_scratch stat -c '%a' team.txt 2>/dev/null || true)"
if [ "$mode" = "640" ]; then
  pass "team.txt really has mode 640"
else
  fail "team.txt has mode '${mode:-missing}' instead of 640"
fi

mode="$(run_in_scratch stat -c '%a' run.sh 2>/dev/null || true)"
if [ "$mode" = "755" ]; then
  pass "run.sh really has mode 755"
else
  fail "run.sh has mode '${mode:-missing}' instead of 755"
fi

finish
