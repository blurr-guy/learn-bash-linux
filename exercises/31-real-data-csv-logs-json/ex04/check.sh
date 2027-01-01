#!/usr/bin/env bash
# Checker for 31-real-data-csv-logs-json/ex04 — JSON service report
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && cat > svc.json <<'EOF'
[{"name":"web","port":8080,"healthy":true,"latency_ms":30},{"name":"api","port":9000,"healthy":true,"latency_ms":12},{"name":"auth","port":443,"healthy":false,"latency_ms":15}]
EOF
 )
run_answer 'svc.json'
expect_exit 0 "mixed services sorted by name: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
service=api port=9000 state=up latency=12
service=auth port=443 state=down latency=15
service=web port=8080 state=up latency=30
up=2 down=1
avg_latency=19.00

UBL_OUT
)" "mixed services sorted by name: stdout is exactly as specified"
expect_stderr_empty "mixed services sorted by name: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && cat > empty.json <<'EOF'
[]
EOF
 )
run_answer 'empty.json'
expect_exit 0 "empty array: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
up=0 down=0
avg_latency=0.00

UBL_OUT
)" "empty array: stdout is exactly as specified"
expect_stderr_empty "empty array: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && cat > one.json <<'EOF'
[{"name":"web front","port":80,"healthy":false,"latency_ms":7}]
EOF
 )
run_answer 'one.json'
expect_exit 0 "single down service and spaces in name: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
service=web front port=80 state=down latency=7
up=0 down=1
avg_latency=7.00

UBL_OUT
)" "single down service and spaces in name: stdout is exactly as specified"
expect_stderr_empty "single down service and spaces in name: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '{"broken": }\n' > bad.json )
run_answer 'bad.json'
expect_exit 1 "invalid JSON: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "invalid JSON: stdout is exactly as specified"
expect_stderr_contains 'json-report.sh: invalid data: bad.json' "invalid JSON: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '{"name":"api"}\n' > obj.json )
run_answer 'obj.json'
expect_exit 1 "JSON object is not an array: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "JSON object is not an array: stdout is exactly as specified"
expect_stderr_contains 'json-report.sh: invalid data: obj.json' "JSON object is not an array: stderr explains the problem"

run_answer 'ghost.json'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'json-report.sh: cannot read: ghost.json' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: json-report.sh FILE' "usage: stderr explains the problem"

finish
