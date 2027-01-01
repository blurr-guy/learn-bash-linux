#!/usr/bin/env bash
# Checker for 32-networking-from-scripts/ex03 — Service API summary
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf '[{"name":"web","port":8080,"healthy":true},{"name":"api","port":9000,"healthy":true},{"name":"auth","port":443,"healthy":false}]\n' > svc.json )
run_answer 'svc.json'
expect_exit 0 "mixed services sorted: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
service=api port=9000 state=up endpoint=http://127.0.0.1:9000/health
service=auth port=443 state=down endpoint=http://127.0.0.1:443/health
service=web port=8080 state=up endpoint=http://127.0.0.1:8080/health
total=3 up=2 down=1

UBL_OUT
)" "mixed services sorted: stdout is exactly as specified"
expect_stderr_empty "mixed services sorted: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '[{"name":"z_app","port":80,"healthy":false},{"name":"A-app","port":81,"healthy":true},{"name":"a_app","port":82,"healthy":true}]\n' > names.json )
run_answer 'names.json'
expect_exit 0 "validated names sort in byte order: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
service=A-app port=81 state=up endpoint=http://127.0.0.1:81/health
service=a_app port=82 state=up endpoint=http://127.0.0.1:82/health
service=z_app port=80 state=down endpoint=http://127.0.0.1:80/health
total=3 up=2 down=1

UBL_OUT
)" "validated names sort in byte order: stdout is exactly as specified"
expect_stderr_empty "validated names sort in byte order: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '[]\n' > empty.json )
run_answer 'empty.json'
expect_exit 0 "empty array: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
total=0 up=0 down=0

UBL_OUT
)" "empty array: stdout is exactly as specified"
expect_stderr_empty "empty array: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '{broken\n' > bad.json )
run_answer 'bad.json'
expect_exit 1 "invalid JSON: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "invalid JSON: stdout is exactly as specified"
expect_stderr_contains 'api-summary.sh: invalid data: bad.json' "invalid JSON: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '[{"name":"api","port":70000,"healthy":true}]\n' > bad.json )
run_answer 'bad.json'
expect_exit 1 "port out of range: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "port out of range: stdout is exactly as specified"
expect_stderr_contains 'api-summary.sh: invalid data: bad.json' "port out of range: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '[{"name":"api","port":80,"healthy":"yes"}]\n' > bad.json )
run_answer 'bad.json'
expect_exit 1 "healthy not boolean: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "healthy not boolean: stdout is exactly as specified"
expect_stderr_contains 'api-summary.sh: invalid data: bad.json' "healthy not boolean: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '{"name":"api","port":80,"healthy":true}\n' > bad.json )
run_answer 'bad.json'
expect_exit 1 "object instead of array: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "object instead of array: stdout is exactly as specified"
expect_stderr_contains 'api-summary.sh: invalid data: bad.json' "object instead of array: stderr explains the problem"

run_answer 'ghost.json'
expect_exit 1 "fetch failure: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "fetch failure: stdout is exactly as specified"
expect_stderr_contains 'api-summary.sh: fetch failed: ghost.json' "fetch failure: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: api-summary.sh SOURCE' "usage: stderr explains the problem"

finish
