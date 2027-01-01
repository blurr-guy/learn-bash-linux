#!/usr/bin/env bash
# Exercise 06 — Symbolic chmod calculator (reference solution)
set -euo pipefail

mode="${1:?usage: answer.sh MODE EXPRESSION}"
expression="${2:?usage: answer.sh MODE EXPRESSION}"

u=$(( (10#$mode / 100) % 10 ))
g=$(( (10#$mode / 10) % 10 ))
o=$(( 10#$mode % 10 ))

IFS=',' read -r -a clauses <<< "$expression"

for clause in "${clauses[@]}"; do
  who="${clause%%[+=-]*}"
  rest="${clause:${#who}}"
  op="${rest:0:1}"
  perms="${rest:1}"

  if [ -z "$who" ]; then
    who="ugo"
  fi
  who="${who//a/ugo}"

  mask=0
  for ((i = 0; i < ${#perms}; i++)); do
    case "${perms:i:1}" in
      r) mask=$((mask | 4)) ;;
      w) mask=$((mask | 2)) ;;
      x) mask=$((mask | 1)) ;;
    esac
  done

  for ((i = 0; i < ${#who}; i++)); do
    case "${who:i:1}" in
      u)
        case "$op" in
          +) u=$((u | mask)) ;;
          -) u=$((u & ~mask)) ;;
          =) u=$mask ;;
        esac
        ;;
      g)
        case "$op" in
          +) g=$((g | mask)) ;;
          -) g=$((g & ~mask)) ;;
          =) g=$mask ;;
        esac
        ;;
      o)
        case "$op" in
          +) o=$((o | mask)) ;;
          -) o=$((o & ~mask)) ;;
          =) o=$mask ;;
        esac
        ;;
    esac
  done
done

printf '%d%d%d\n' "$u" "$g" "$o"
