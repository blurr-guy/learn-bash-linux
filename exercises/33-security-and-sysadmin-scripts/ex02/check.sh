#!/usr/bin/env bash
# Checker for 33-security-and-sysadmin-scripts/ex02 — Manifest verifier
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf pkg && mkdir -p pkg/sub && printf 'alpha\n' > pkg/a.txt && printf 'beta\n' > pkg/sub/b.txt; h1=$(sha256sum pkg/a.txt | cut -d' ' -f1); h2=$(sha256sum pkg/sub/b.txt | cut -d' ' -f1 | tr 'a-f' 'A-F'); printf '# manifest\n\n%s  a.txt\n%s  sub/b.txt\n' "$h1" "$h2" > manifest.sha )
run_answer 'manifest.sha' 'pkg'
expect_exit 0 "all match including subdirectory and uppercase digest: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ok a.txt
ok sub/b.txt
ok=2 mismatch=0 missing=0

UBL_OUT
)" "all match including subdirectory and uppercase digest: stdout is exactly as specified"
expect_stderr_empty "all match including subdirectory and uppercase digest: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf pkg && mkdir -p pkg && printf 'original\n' > pkg/changed.txt && printf 'gone\n' > pkg/deleted.txt; h1=$(sha256sum pkg/changed.txt | cut -d' ' -f1); h2=$(sha256sum pkg/deleted.txt | cut -d' ' -f1); printf '%s  changed.txt\n%s  deleted.txt\n' "$h1" "$h2" > m.sha; printf 'tampered\n' > pkg/changed.txt; rm -f -- pkg/deleted.txt )
run_answer 'm.sha' 'pkg'
expect_exit 1 "mismatch and missing: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
mismatch changed.txt
missing deleted.txt
ok=0 mismatch=1 missing=1

UBL_OUT
)" "mismatch and missing: stdout is exactly as specified"
expect_stderr_empty "mismatch and missing: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf pkg && mkdir -p pkg && printf '' > pkg/empty.bin; h=$(sha256sum pkg/empty.bin | cut -d' ' -f1); printf '%s  empty.bin\r\n' "$h" > m.sha )
run_answer 'm.sha' 'pkg'
expect_exit 0 "CRLF manifest and empty file: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ok empty.bin
ok=1 mismatch=0 missing=0

UBL_OUT
)" "CRLF manifest and empty file: stdout is exactly as specified"
expect_stderr_empty "CRLF manifest and empty file: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf pkg && mkdir -p pkg && printf '# nothing\n' > m.sha )
run_answer 'm.sha' 'pkg'
expect_exit 0 "empty manifest: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ok=0 mismatch=0 missing=0

UBL_OUT
)" "empty manifest: stdout is exactly as specified"
expect_stderr_empty "empty manifest: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf pkg && mkdir -p pkg && printf 'x\n' > pkg/a.txt; h=$(sha256sum pkg/a.txt | cut -d' ' -f1); printf '%s  a.txt\n%s  a.txt\n' "$h" "$h" > m.sha )
run_answer 'm.sha' 'pkg'
expect_exit 2 "duplicate path rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "duplicate path rejected: stdout is exactly as specified"
expect_stderr_contains 'verify-manifest.sh: bad manifest line 2:' "duplicate path rejected: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '# c\n\n0000000000000000000000000000000000000000000000000000000000000000  ../etc/passwd\n' > m.sha && mkdir -p pkg )
run_answer 'm.sha' 'pkg'
expect_exit 2 "traversal path rejected on physical line 3: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "traversal path rejected on physical line 3: stdout is exactly as specified"
expect_stderr_contains 'verify-manifest.sh: bad manifest line 3:' "traversal path rejected on physical line 3: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz  a.txt\n' > m.sha && mkdir -p pkg )
run_answer 'm.sha' 'pkg'
expect_exit 2 "bad digest hex rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad digest hex rejected: stdout is exactly as specified"
expect_stderr_contains 'verify-manifest.sh: bad manifest line 1:' "bad digest hex rejected: stderr explains the problem"

( cd "$CHECK_SCRATCH" && mkdir -p pkg )
run_answer 'ghost.sha' 'pkg'
expect_exit 1 "missing manifest: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing manifest: stdout is exactly as specified"
expect_stderr_contains 'verify-manifest.sh: cannot read manifest: ghost.sha' "missing manifest: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '# empty\n' > m.sha && printf 'x\n' > notdir )
run_answer 'm.sha' 'notdir'
expect_exit 1 "directory target not a directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "directory target not a directory: stdout is exactly as specified"
expect_stderr_contains 'verify-manifest.sh: not a directory: notdir' "directory target not a directory: stderr explains the problem"

run_answer 'm.sha'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: verify-manifest.sh MANIFEST DIR' "usage: stderr explains the problem"

finish
