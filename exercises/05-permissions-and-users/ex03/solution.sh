#!/usr/bin/env bash
# Exercise 03 — umask laboratory (reference solution)
set -euo pipefail

mask="${1:?usage: answer.sh UMASK}"

rm -rf file.txt dir
umask "$mask"

printf 'new file\n' > file.txt
mkdir dir

printf 'file %s\n' "$(stat -c '%a' file.txt)"
printf 'dir %s\n' "$(stat -c '%a' dir)"
