#!/usr/bin/env bash
# Checker for 19-first-script/ex05 — Shell script sanity checker
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf '#!/usr/bin/env bash\necho hi\n' > good.sh )
run_answer 'good.sh'
expect_exit 0 "valid bash script: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
shebang=ok
syntax=ok

UBL_OUT
)" "valid bash script: stdout is exactly as specified"
expect_stderr_empty "valid bash script: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'echo hi\n' > bare.sh )
run_answer 'bare.sh'
expect_exit 0 "no shebang but valid syntax: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
shebang=missing
syntax=ok

UBL_OUT
)" "no shebang but valid syntax: stdout is exactly as specified"
expect_stderr_empty "no shebang but valid syntax: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '#!/bin/sh\necho hi\n' > sh.sh )
run_answer 'sh.sh'
expect_exit 0 "other shebang valid bash syntax: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
shebang=other
syntax=ok

UBL_OUT
)" "other shebang valid bash syntax: stdout is exactly as specified"
expect_stderr_empty "other shebang valid bash syntax: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '#!/usr/bin/env bash\nif true; then\necho oops\n' > bad.sh )
run_answer 'bad.sh'
expect_exit 1 "syntax error exits 1: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
shebang=ok
syntax=error

UBL_OUT
)" "syntax error exits 1: stdout is exactly as specified"
expect_stderr_empty "syntax error exits 1: nothing is written to stderr"

run_answer 'ghost.sh'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'check-script.sh: cannot read: ghost.sh' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: check-script.sh FILE' "usage: stderr explains the problem"

finish
