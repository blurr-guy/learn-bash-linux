#!/usr/bin/env bash
# Checker for 33-security-and-sysadmin-scripts/ex06 — Release security gate
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf pkg && mkdir -p pkg/sub && printf 'alpha\n' > pkg/a.txt && printf 'beta\n' > pkg/sub/b.txt && chmod 644 pkg/a.txt pkg/sub/b.txt && h1=$(sha256sum pkg/a.txt | cut -d' ' -f1) && h2=$(sha256sum pkg/sub/b.txt | cut -d' ' -f1) && printf '%s  sub/b.txt\n%s  a.txt\n' "$h2" "$h1" > manifest.sha && printf 'Oct 10 10:00:01 web sshd[1]: Failed password for root from 203.0.113.5 port 1 ssh2\nOct 10 10:00:02 web sshd[2]: Failed password for root from 203.0.113.5 port 2 ssh2\nOct 10 10:00:03 web sshd[3]: Accepted password for ada from 192.0.2.10 port 3 ssh2\n' > auth.log )
run_answer 'pkg' 'manifest.sha' 'auth.log'
expect_exit 0 "clean release passes: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
integrity ok a.txt
integrity ok sub/b.txt
integrity_findings=0
permission_findings=0
suspicious_ips=0
failed_events=2
verdict=pass

UBL_OUT
)" "clean release passes: stdout is exactly as specified"
expect_stderr_empty "clean release passes: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf pkg && mkdir -p pkg && printf 'good\n' > pkg/good.txt && printf 'orig\n' > pkg/changed.txt && printf 'gone\n' > pkg/gone.txt && h1=$(sha256sum pkg/good.txt | cut -d' ' -f1) && h2=$(sha256sum pkg/changed.txt | cut -d' ' -f1) && h3=$(sha256sum pkg/gone.txt | cut -d' ' -f1) && printf '%s  good.txt\n%s  changed.txt\n%s  gone.txt\n' "$h1" "$h2" "$h3" > m.sha && printf 'tampered\n' > pkg/changed.txt && rm -f -- pkg/gone.txt && chmod 644 pkg/good.txt pkg/changed.txt && chmod 4755 pkg/good.txt && printf 'Oct 10 10:00:01 web sshd[1]: Failed password for root from 198.51.100.4 port 1 ssh2\nOct 10 10:00:02 web sshd[2]: Failed password for invalid user x from 198.51.100.4 port 2 ssh2\nOct 10 10:00:03 web sshd[3]: Failed password for root from 198.51.100.4 port 3 ssh2\nOct 10 10:00:04 web sshd[4]: Failed password for root from 198.51.100.4 port 4 ssh2\nOct 10 10:00:05 web sshd[5]: Failed password for bob from 203.0.113.9 port 5 ssh2\n' > auth.log )
run_answer 'pkg' 'm.sha' 'auth.log'
expect_exit 1 "tampered and missing files with permission and auth findings fail: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
integrity mismatch changed.txt
integrity missing gone.txt
integrity ok good.txt
integrity_findings=2
setuid 4755 pkg/good.txt
permission_findings=1
suspicious 198.51.100.4 failed=4
suspicious_ips=1
failed_events=5
verdict=fail

UBL_OUT
)" "tampered and missing files with permission and auth findings fail: stdout is exactly as specified"
expect_stderr_empty "tampered and missing files with permission and auth findings fail: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf pkg && mkdir -p pkg && printf 'x\n' > pkg/a.txt && chmod 666 pkg/a.txt && h=$(sha256sum pkg/a.txt | cut -d' ' -f1) && printf '%s  a.txt\n' "$h" > m.sha && printf 'Oct 10 10:00:01 web sshd[1]: Failed password for root from 203.0.113.7 port 1 ssh2\r\nOct 10 10:00:02 web sshd[2]: Failed password for root from 203.0.113.7 port 2 ssh2\r\nOct 10 10:00:03 web sshd[3]: Failed password for root from 203.0.113.7 port 3 ssh2\r\n' > auth.log )
run_answer 'pkg' 'm.sha' 'auth.log'
expect_exit 1 "only suspicious auth fails with world writable: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
integrity ok a.txt
integrity_findings=0
world-writable 666 pkg/a.txt
permission_findings=1
suspicious 203.0.113.7 failed=3
suspicious_ips=1
failed_events=3
verdict=fail

UBL_OUT
)" "only suspicious auth fails with world writable: stdout is exactly as specified"
expect_stderr_empty "only suspicious auth fails with world writable: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf pkg && mkdir -p pkg && printf 'x\n' > pkg/a.txt && chmod 644 pkg/a.txt && printf '# empty\n' > m.sha && printf '' > auth.log )
run_answer 'pkg' 'm.sha' 'auth.log'
expect_exit 0 "empty manifest and auth log pass if permissions clean: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
integrity_findings=0
permission_findings=0
suspicious_ips=0
failed_events=0
verdict=pass

UBL_OUT
)" "empty manifest and auth log pass if permissions clean: stdout is exactly as specified"
expect_stderr_empty "empty manifest and auth log pass if permissions clean: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf pkg && mkdir -p pkg && printf '# c\n\nbadline\n' > m.sha && printf '' > auth.log )
run_answer 'pkg' 'm.sha' 'auth.log'
expect_exit 2 "bad manifest line aborts with no stdout: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad manifest line aborts with no stdout: stdout is exactly as specified"
expect_stderr_contains 'release-gate.sh: bad manifest line 3: badline' "bad manifest line aborts with no stdout: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '' > m.sha && printf '' > auth.log )
run_answer 'ghostpkg' 'm.sha' 'auth.log'
expect_exit 1 "missing package: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing package: stdout is exactly as specified"
expect_stderr_contains 'release-gate.sh: not a directory: ghostpkg' "missing package: stderr explains the problem"

( cd "$CHECK_SCRATCH" && rm -rf pkg && mkdir -p pkg && printf '' > auth.log )
run_answer 'pkg' 'ghost.sha' 'auth.log'
expect_exit 1 "missing manifest: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing manifest: stdout is exactly as specified"
expect_stderr_contains 'release-gate.sh: cannot read manifest: ghost.sha' "missing manifest: stderr explains the problem"

( cd "$CHECK_SCRATCH" && rm -rf pkg && mkdir -p pkg && printf '' > m.sha )
run_answer 'pkg' 'm.sha' 'ghost.log'
expect_exit 1 "missing log: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing log: stdout is exactly as specified"
expect_stderr_contains 'release-gate.sh: cannot read log: ghost.log' "missing log: stderr explains the problem"

run_answer 'pkg' 'm.sha'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: release-gate.sh PACKAGE MANIFEST AUTH_LOG' "usage: stderr explains the problem"

finish
