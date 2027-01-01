#!/usr/bin/env bash
# Checker for 32-networking-from-scripts/ex06 — Offline service mesh checker
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf mesh && mkdir -p mesh && cat > catalog.json <<'EOF'
[{"name":"web","host":"203.0.113.20","port":80,"file":"web.json"},{"name":"api","host":"192.0.2.10","port":8080,"file":"api.json"}]
EOF
printf '{"service":"api","status":"ok"}\n' > mesh/api.json
printf '{"service":"web","status":"degraded"}\n' > mesh/web.json
 )
run_answer 'catalog.json' 'mesh'
expect_exit 0 "all services respond sorted by name: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
check api http://192.0.2.10:8080 status=ok
check web http://203.0.113.20:80 status=degraded
ok=2 fail=0

UBL_OUT
)" "all services respond sorted by name: stdout is exactly as specified"
expect_stderr_empty "all services respond sorted by name: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf mesh2 && mkdir -p mesh2 && cat > cat2.json <<'EOF'
[{"name":"web","host":"198.51.100.7","port":443,"file":"web.json"},{"name":"api","host":"192.0.2.10","port":8080,"file":"api.json"},{"name":"db","host":"203.0.113.9","port":5432,"file":"db.json"},{"name":"cache","host":"203.0.113.10","port":6379,"file":"cache.json"}]
EOF
printf '{"service":"web","status":"ok"}\n' > mesh2/web.json
printf '{"service":"other","status":"ok"}\n' > mesh2/api.json
printf '{broken\n' > mesh2/db.json
 )
run_answer 'cat2.json' 'mesh2'
expect_exit 1 "mismatch invalid and missing fail while others continue: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
check api http://192.0.2.10:8080 status=fail
check cache http://203.0.113.10:6379 status=fail
check db http://203.0.113.9:5432 status=fail
check web http://198.51.100.7:443 status=ok
ok=1 fail=3

UBL_OUT
)" "mismatch invalid and missing fail while others continue: stdout is exactly as specified"
expect_stderr_empty "mismatch invalid and missing fail while others continue: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf mesh3 && mkdir -p mesh3 && printf '[]\n' > empty.json )
run_answer 'empty.json' 'mesh3'
expect_exit 0 "empty catalog: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ok=0 fail=0

UBL_OUT
)" "empty catalog: stdout is exactly as specified"
expect_stderr_empty "empty catalog: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf mesh4 && mkdir -p mesh4 && printf '[{"name":"api","host":"10.0.0.1","port":80,"file":"a.json"}]\n' > bad.json )
run_answer 'bad.json' 'mesh4'
expect_exit 1 "non documentation host rejected: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "non documentation host rejected: stdout is exactly as specified"
expect_stderr_contains 'mesh-check.sh: invalid catalog: bad.json' "non documentation host rejected: stderr explains the problem"

( cd "$CHECK_SCRATCH" && rm -rf mesh5 && mkdir -p mesh5 && printf '[{"name":"api","host":"192.0.2.010","port":80,"file":"a.json"}]\n' > bad.json )
run_answer 'bad.json' 'mesh5'
expect_exit 1 "leading zero host octet rejected: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "leading zero host octet rejected: stdout is exactly as specified"
expect_stderr_contains 'mesh-check.sh: invalid catalog: bad.json' "leading zero host octet rejected: stderr explains the problem"

( cd "$CHECK_SCRATCH" && rm -rf mesh6 && mkdir -p mesh6 && printf '[{"name":"api","host":"192.0.2.10","port":80,"file":"../a.json"}]\n' > bad.json )
run_answer 'bad.json' 'mesh6'
expect_exit 1 "file path with slash rejected: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "file path with slash rejected: stdout is exactly as specified"
expect_stderr_contains 'mesh-check.sh: invalid catalog: bad.json' "file path with slash rejected: stderr explains the problem"

( cd "$CHECK_SCRATCH" && rm -rf mesh7 && mkdir -p mesh7 && printf '[{"name":"api","host":"192.0.2.10","port":80,"file":"a.json"},{"name":"api","host":"192.0.2.11","port":81,"file":"b.json"}]\n' > bad.json )
run_answer 'bad.json' 'mesh7'
expect_exit 1 "duplicate names rejected: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "duplicate names rejected: stdout is exactly as specified"
expect_stderr_contains 'mesh-check.sh: invalid catalog: bad.json' "duplicate names rejected: stderr explains the problem"

( cd "$CHECK_SCRATCH" && rm -rf mesh8 && mkdir -p mesh8 && printf '{oops\n' > bad.json )
run_answer 'bad.json' 'mesh8'
expect_exit 1 "malformed catalog JSON: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "malformed catalog JSON: stdout is exactly as specified"
expect_stderr_contains 'mesh-check.sh: invalid catalog: bad.json' "malformed catalog JSON: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '[]\n' > c.json )
run_answer 'c.json' 'ghostdir'
expect_exit 1 "missing directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing directory: stdout is exactly as specified"
expect_stderr_contains 'mesh-check.sh: not a directory: ghostdir' "missing directory: stderr explains the problem"

run_answer 'ghost.json' 'mesh'
expect_exit 1 "missing catalog: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing catalog: stdout is exactly as specified"
expect_stderr_contains 'mesh-check.sh: cannot read catalog: ghost.json' "missing catalog: stderr explains the problem"

run_answer 'c.json'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: mesh-check.sh CATALOG DIR' "usage: stderr explains the problem"

finish
