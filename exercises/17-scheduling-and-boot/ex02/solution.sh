#!/usr/bin/env bash
# Exercise 02 — Generate a crontab from plain-English specs (reference solution)
set -euo pipefail

spec="${1:?usage: answer.sh SPEC_FILE}"

while read -r kind rest; do
  [ -n "${kind:-}" ] || continue
  case "$kind" in
    daily)
      time="${rest%% *}"
      cmd="${rest#* }"
      IFS=: read -r h m <<<"$time"
      printf '%d %d * * * %s\n' "$((10#$m))" "$((10#$h))" "$cmd"
      ;;
    weekly)
      day="${rest%% *}"
      rest="${rest#* }"
      time="${rest%% *}"
      cmd="${rest#* }"
      IFS=: read -r h m <<<"$time"
      case "$day" in
        sun) d=0 ;;
        mon) d=1 ;;
        tue) d=2 ;;
        wed) d=3 ;;
        thu) d=4 ;;
        fri) d=5 ;;
        sat) d=6 ;;
        *)
          printf 'unknown weekday: %s\n' "$day" >&2
          exit 1
          ;;
      esac
      printf '%d %d * * %d %s\n' "$((10#$m))" "$((10#$h))" "$d" "$cmd"
      ;;
    monthly)
      time="${rest%% *}"
      cmd="${rest#* }"
      IFS=: read -r h m <<<"$time"
      printf '%d %d 1 * * %s\n' "$((10#$m))" "$((10#$h))" "$cmd"
      ;;
    every)
      n="${rest%% *}"
      rest="${rest#* }"
      unit="${rest%% *}"
      cmd="${rest#* }"
      if [ "$unit" != "minutes" ]; then
        printf 'expected "minutes", got: %s\n' "$unit" >&2
        exit 1
      fi
      printf '*/%d * * * * %s\n' "$((10#$n))" "$cmd"
      ;;
    *)
      printf 'unknown spec keyword: %s\n' "$kind" >&2
      exit 1
      ;;
  esac
done <"$spec"
