#!/usr/bin/env bash
# Checker for 32-networking-from-scripts/ex02 — Endpoint list validator
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf '# services\r\nweb 192.0.2.10 80\r\n\napi-admin 203.0.113.5 08080\r\n' > list.txt )
run_answer 'list.txt'
expect_exit 0 "valid list with comments blanks and CRLF: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=2
endpoint=http://192.0.2.10/80/web
endpoint=http://203.0.113.5/8080/api-admin

UBL_OUT
)" "valid list with comments blanks and CRLF: stdout is exactly as specified"
expect_stderr_empty "valid list with comments blanks and CRLF: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '# none\n\n' > empty.txt )
run_answer 'empty.txt'
expect_exit 0 "comments only: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=0

UBL_OUT
)" "comments only: stdout is exactly as specified"
expect_stderr_empty "comments only: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'web 192.0.2.10 80\nbroken 192.0.2.10\n' > bad.txt )
run_answer 'bad.txt'
expect_exit 2 "bad field count: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad field count: stdout is exactly as specified"
expect_stderr_contains 'endpoint-list.sh: bad line 2: broken 192.0.2.10' "bad field count: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'web 192.0.2.10 80 extra\n' > bad.txt )
run_answer 'bad.txt'
expect_exit 2 "extra field rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "extra field rejected: stdout is exactly as specified"
expect_stderr_contains 'endpoint-list.sh: bad line 1: web 192.0.2.10 80 extra' "extra field rejected: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '# x\n\nweb 192.0.2.256 80\n' > bad.txt )
run_answer 'bad.txt'
expect_exit 2 "octet out of range on physical line 3: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "octet out of range on physical line 3: stdout is exactly as specified"
expect_stderr_contains 'endpoint-list.sh: bad line 3: web 192.0.2.256 80' "octet out of range on physical line 3: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'web 192.00.2.10 80\n' > bad.txt )
run_answer 'bad.txt'
expect_exit 2 "leading zero octet rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "leading zero octet rejected: stdout is exactly as specified"
expect_stderr_contains 'endpoint-list.sh: bad line 1: web 192.00.2.10 80' "leading zero octet rejected: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'web 192.0.2.10 65536\n' > bad.txt )
run_answer 'bad.txt'
expect_exit 2 "port out of range: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "port out of range: stdout is exactly as specified"
expect_stderr_contains 'endpoint-list.sh: bad line 1: web 192.0.2.10 65536' "port out of range: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '9web 192.0.2.10 80\n' > bad.txt )
run_answer 'bad.txt'
expect_exit 2 "invalid name: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "invalid name: stdout is exactly as specified"
expect_stderr_contains 'endpoint-list.sh: bad line 1: 9web 192.0.2.10 80' "invalid name: stderr explains the problem"

run_answer 'ghost.txt'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'endpoint-list.sh: cannot read: ghost.txt' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: endpoint-list.sh FILE' "usage: stderr explains the problem"

finish
