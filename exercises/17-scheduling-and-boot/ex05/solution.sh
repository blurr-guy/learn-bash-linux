#!/usr/bin/env bash
# Exercise 05 — When will it run next? (reference solution)
set -euo pipefail

usage='usage: answer.sh "CRON_EXPR" "YYYY-MM-DD HH:MM"'
expr="${1:?$usage}"
ref="${2:?$usage}"

read -r f1 f2 f3 f4 f5 <<<"$expr"
ref_epoch="$(date -u -d "$ref" '+%s')"
ref_day="$(date -u -d "@$ref_epoch" '+%F')"
ref_dow="$(date -u -d "@$ref_epoch" '+%w')"

show() {
  date -u -d "@$1" '+%Y-%m-%d %H:%M'
}

if [[ "$f1" == \*/[0-9]* && "$f2" == "*" && "$f3" == "*" && "$f4" == "*" && "$f5" == "*" ]]; then
  step_min="${f1#\*/}"
  step=$(( 10#$step_min * 60 ))
  if [ "$step" -le 0 ]; then
    printf 'step must be positive: %s\n' "$expr" >&2
    exit 1
  fi
  next=$(( ref_epoch - (ref_epoch % step) + step ))
  for i in 0 1 2; do
    show $(( next + i * step ))
  done
elif [[ "$f1" =~ ^[0-9]+$ && "$f2" =~ ^[0-9]+$ && "$f3" == "*" && "$f4" == "*" && "$f5" == "*" ]]; then
  at="$(printf '%02d:%02d' "$((10#$f2))" "$((10#$f1))")"
  next="$(date -u -d "$ref_day $at" '+%s')"
  if [ "$next" -le "$ref_epoch" ]; then
    next=$(( next + 86400 ))
  fi
  for i in 0 1 2; do
    show $(( next + i * 86400 ))
  done
elif [[ "$f1" =~ ^[0-9]+$ && "$f2" =~ ^[0-9]+$ && "$f3" == "*" && "$f4" == "*" && "$f5" =~ ^[0-9]+$ ]]; then
  at="$(printf '%02d:%02d' "$((10#$f2))" "$((10#$f1))")"
  dow=$((10#$f5))
  if [ "$dow" -eq 7 ]; then
    dow=0
  fi
  base="$(date -u -d "$ref_day $at" '+%s')"
  ahead=$(( (dow - 10#$ref_dow + 7) % 7 ))
  next=$(( base + ahead * 86400 ))
  if [ "$next" -le "$ref_epoch" ]; then
    next=$(( next + 7 * 86400 ))
  fi
  for i in 0 1 2; do
    show $(( next + i * 7 * 86400 ))
  done
else
  printf 'unsupported cron expression: %s\n' "$expr" >&2
  exit 1
fi
