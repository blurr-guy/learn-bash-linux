#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -eq 0 ]; then echo "usage: palindrome.sh WORD..." >&2; exit 2; fi
is_palindrome() {
  local raw=$1 clean='' ch i rev=''
  raw=${raw,,}
  for ((i = 0; i < ${#raw}; i++)); do
    ch=${raw:i:1}
    case $ch in [a-z0-9]) clean+=$ch ;; esac
  done
  [ -n "$clean" ] || return 1
  for ((i = ${#clean} - 1; i >= 0; i--)); do rev+=${clean:i:1}; done
  [ "$clean" = "$rev" ]
}
yes=0
total=0
for w in "$@"; do
  total=$((total + 1))
  if is_palindrome "$w"; then yes=$((yes + 1)); printf 'yes %s\n' "$w"; else printf 'no %s\n' "$w"; fi
done
printf 'palindromes=%d/%d\n' "$yes" "$total"
