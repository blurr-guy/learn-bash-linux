#!/usr/bin/env bash
# Checker for 10-sed-stream-editor/ex06 — Tidy a file in place with sed
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf '  alpha   beta  \n\n\tOPEN  the  door \t\nREOPEN OPENING OPEN\n' > doc.txt )
run_answer 'doc.txt'
expect_exit 0 "messy lines tidied and backed up: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
changed doc.txt lines=3

UBL_OUT
)" "messy lines tidied and backed up: stdout is exactly as specified"
expect_stderr_empty "messy lines tidied and backed up: nothing is written to stderr"
expect_file_eq 'doc.txt' "$(cat <<'UBL_FILE'
alpha beta
CLOSED the door
REOPEN OPENING CLOSED
UBL_FILE
)" "messy lines tidied and backed up: doc.txt has the expected content"
expect_file_eq 'doc.txt.orig' "$(cat <<'UBL_FILE'
  alpha   beta  

	OPEN  the  door 	
REOPEN OPENING OPEN
UBL_FILE
)" "messy lines tidied and backed up: doc.txt.orig has the expected content"

( cd "$CHECK_SCRATCH" && printf '   \n\t\n' > blank.txt )
run_answer 'blank.txt'
expect_exit 0 "all blank becomes zero lines: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
changed blank.txt lines=0

UBL_OUT
)" "all blank becomes zero lines: stdout is exactly as specified"
expect_stderr_empty "all blank becomes zero lines: nothing is written to stderr"
expect_file_eq 'blank.txt' "$(cat <<'UBL_FILE'

UBL_FILE
)" "all blank becomes zero lines: blank.txt has the expected content"
expect_file_eq 'blank.txt.orig' "$(cat <<'UBL_FILE'
   
	
UBL_FILE
)" "all blank becomes zero lines: blank.txt.orig has the expected content"

run_answer 'ghost.txt'
expect_exit 1 "missing file no backup: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file no backup: stdout is exactly as specified"
expect_stderr_contains 'cannot read: ghost.txt' "missing file no backup: stderr explains the problem"
expect_file_missing 'ghost.txt.orig' "missing file no backup: ghost.txt.orig is not created"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: tidy.sh FILE' "usage: stderr explains the problem"

finish
