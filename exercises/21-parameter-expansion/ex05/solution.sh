#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then
  echo "usage: word-report.sh TEXT" >&2
  exit 2
fi
text=${1,,}
set -f
words=0
chars=0
longest=-
for w in $text; do
  words=$((words + 1))
  len=${#w}
  chars=$((chars + len))
  if [ "$words" -eq 1 ] || [ "$len" -gt "${#longest}" ]; then
    longest=$w
  fi
  printf '%s len=%d\n' "$w" "$len"
done
printf 'words=%d chars=%d longest=%s\n' "$words" "$chars" "$longest"
