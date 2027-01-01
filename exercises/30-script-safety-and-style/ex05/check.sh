#!/usr/bin/env bash
# Checker for 30-script-safety-and-style/ex05 — Safe config validator
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf '# portal config\n\nAPP_NAME=unix-lab\nCOUNT=1\nMODE=fast\nCOUNT=3\nPATH_EXTRA=/opt/x\nEMPTY=\n' > app.conf )
run_answer 'app.conf'
expect_exit 0 "valid config with comments blanks and duplicate: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
APP_NAME=unix-lab
COUNT=3
EMPTY=
MODE=fast
PATH_EXTRA=/opt/x
count=5

UBL_OUT
)" "valid config with comments blanks and duplicate: stdout is exactly as specified"
expect_stderr_empty "valid config with comments blanks and duplicate: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '# nothing here\n\n' > only.conf )
run_answer 'only.conf'
expect_exit 0 "comments only: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=0

UBL_OUT
)" "comments only: stdout is exactly as specified"
expect_stderr_empty "comments only: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && cat > bad.conf <<'EOF'
SAFE=1
BAD=$(whoami)
EOF
 )
run_answer 'bad.conf'
expect_exit 2 "command substitution value rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "command substitution value rejected: stdout is exactly as specified"
expect_stderr_contains 'validate-config.sh: bad line 2: BAD=' "command substitution value rejected: stderr explains the problem"
expect_stderr_contains 'whoami' "command substitution value rejected: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'OK=1\nBAD=two words\n' > space.conf )
run_answer 'space.conf'
expect_exit 2 "space in value rejected with line number: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "space in value rejected with line number: stdout is exactly as specified"
expect_stderr_contains 'validate-config.sh: bad line 2: BAD=two words' "space in value rejected with line number: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'JUSTKEY\n' > noeq.conf )
run_answer 'noeq.conf'
expect_exit 2 "missing equals rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing equals rejected: stdout is exactly as specified"
expect_stderr_contains 'validate-config.sh: bad line 1: JUSTKEY' "missing equals rejected: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'SAFE=1\n1BAD=x\n' > key.conf )
run_answer 'key.conf'
expect_exit 2 "bad key rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad key rejected: stdout is exactly as specified"
expect_stderr_contains 'validate-config.sh: bad line 2: 1BAD=x' "bad key rejected: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'OK=1\r\n' > crlf.conf )
run_answer 'crlf.conf'
expect_exit 2 "CRLF rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "CRLF rejected: stdout is exactly as specified"
expect_stderr_contains 'validate-config.sh: bad line 1: OK=1' "CRLF rejected: stderr explains the problem"

run_answer 'ghost.conf'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'validate-config.sh: cannot read: ghost.conf' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: validate-config.sh FILE' "usage: stderr explains the problem"

finish
