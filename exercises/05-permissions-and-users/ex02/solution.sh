#!/usr/bin/env bash
# Exercise 02 — Decode a mode string (reference solution)
set -euo pipefail

mode="${1:?usage: answer.sh MODE}"
if [ "${#mode}" -ne 10 ]; then
  printf 'mode must be exactly 10 characters\n' >&2
  exit 1
fi

permissions="${mode:1}"
octal=""

for ((triplet = 0; triplet < 9; triplet += 3)); do
  value=0
  for ((offset = 0; offset < 3; offset++)); do
    case "${permissions:triplet+offset:1}" in
      r) value=$((value + 4)) ;;
      w) value=$((value + 2)) ;;
      x) value=$((value + 1)) ;;
      -) ;;
      *)
        printf 'invalid permission character: %s\n' "${permissions:triplet+offset:1}" >&2
        exit 1
        ;;
    esac
  done
  octal+="$value"
done

printf '%s\n' "$octal"
