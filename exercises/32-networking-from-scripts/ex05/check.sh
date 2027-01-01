#!/usr/bin/env bash
# Checker for 32-networking-from-scripts/ex05 — Service registry report
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && cat > reg.json <<'EOF'
[{"name":"web","owner":"ops","port":9000,"healthy":true},{"name":"api","owner":"core","port":8080,"healthy":true},{"name":"metrics","owner":"ops","port":443,"healthy":false},{"name":"auth","owner":"core","port":8080,"healthy":false}]
EOF
 )
run_answer 'reg.json'
expect_exit 0 "mixed owners sorted with numeric ports: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
total=4 up=2 down=2
owner core total=2 up=1 ports=8080,8080
owner ops total=2 up=1 ports=443,9000

UBL_OUT
)" "mixed owners sorted with numeric ports: stdout is exactly as specified"
expect_stderr_empty "mixed owners sorted with numeric ports: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '[{"name":"a","owner":"zeta","port":80,"healthy":true},{"name":"b","owner":"Alpha","port":81,"healthy":true}]\n' > reg.json )
run_answer 'reg.json'
expect_exit 0 "owner byte order uppercase before lowercase: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
total=2 up=2 down=0
owner Alpha total=1 up=1 ports=81
owner zeta total=1 up=1 ports=80

UBL_OUT
)" "owner byte order uppercase before lowercase: stdout is exactly as specified"
expect_stderr_empty "owner byte order uppercase before lowercase: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '[]\n' > empty.json )
run_answer 'empty.json'
expect_exit 0 "empty array: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
total=0 up=0 down=0

UBL_OUT
)" "empty array: stdout is exactly as specified"
expect_stderr_empty "empty array: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '[{"name":"api","owner":"core","port":80,"healthy":true},{"name":"api","owner":"ops","port":81,"healthy":true}]\n' > dup.json )
run_answer 'dup.json'
expect_exit 1 "duplicate names rejected: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "duplicate names rejected: stdout is exactly as specified"
expect_stderr_contains 'registry-report.sh: invalid data: dup.json' "duplicate names rejected: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '[{"name":"api","owner":"core","port":"80","healthy":true}]\n' > bad.json )
run_answer 'bad.json'
expect_exit 1 "string port rejected: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "string port rejected: stdout is exactly as specified"
expect_stderr_contains 'registry-report.sh: invalid data: bad.json' "string port rejected: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '[{"name":"api","owner":"core ops","port":80,"healthy":true}]\n' > bad.json )
run_answer 'bad.json'
expect_exit 1 "invalid owner rejected: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "invalid owner rejected: stdout is exactly as specified"
expect_stderr_contains 'registry-report.sh: invalid data: bad.json' "invalid owner rejected: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '{oops\n' > bad.json )
run_answer 'bad.json'
expect_exit 1 "malformed JSON rejected: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "malformed JSON rejected: stdout is exactly as specified"
expect_stderr_contains 'registry-report.sh: invalid data: bad.json' "malformed JSON rejected: stderr explains the problem"

run_answer 'ghost.json'
expect_exit 1 "fetch failure: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "fetch failure: stdout is exactly as specified"
expect_stderr_contains 'registry-report.sh: fetch failed: ghost.json' "fetch failure: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: registry-report.sh SOURCE' "usage: stderr explains the problem"

finish
