#!/usr/bin/env bash
# Checker for 03-files-inodes-and-links/ex06 — Link and inode audit
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && mkdir -p tree/sub && printf a > tree/real.txt && ln tree/real.txt tree/sub/hard.txt && ln -s real.txt tree/good-link && ln -s missing.txt tree/sub/broken-link && printf b > tree/plain.txt )
run_answer 'tree'
expect_exit 0 "tree with broken link, good link and hard link: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
BROKEN SYMLINKS
tree/sub/broken-link

HARD LINKS (nlink>=2)
tree/real.txt nlink=2
tree/sub/hard.txt nlink=2

UBL_OUT
)" "tree with broken link, good link and hard link: stdout is exactly as specified"
expect_stderr_empty "tree with broken link, good link and hard link: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && mkdir -p clean/a && printf x > clean/a/one.txt && printf y > clean/two.txt && ln -s a/one.txt clean/ok-link )
run_answer 'clean'
expect_exit 0 "clean tree prints none in both sections: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
BROKEN SYMLINKS
(none)

HARD LINKS (nlink>=2)
(none)

UBL_OUT
)" "clean tree prints none in both sections: stdout is exactly as specified"
expect_stderr_empty "clean tree prints none in both sections: nothing is written to stderr"

run_answer 'clean/'
expect_exit 0 "trailing slash still yields clean paths: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
BROKEN SYMLINKS
(none)

HARD LINKS (nlink>=2)
(none)

UBL_OUT
)" "trailing slash still yields clean paths: stdout is exactly as specified"
expect_stderr_empty "trailing slash still yields clean paths: nothing is written to stderr"

run_answer "$@"
expect_exit 2 "bad usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad usage: stdout is exactly as specified"
expect_stderr_contains 'usage: audit.sh DIR' "bad usage: stderr explains the problem"

finish
