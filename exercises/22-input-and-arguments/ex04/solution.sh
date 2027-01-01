#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -eq 0 ]; then :; fi
usage() { echo "usage: greet-opts.sh [-u] [-n NAME] [-t COUNT]"; }
upper=0
name=world
raw_count=1
OPTIND=1
while getopts ':un:t:h' opt; do
  case $opt in
    u) upper=1 ;;
    n) name=$OPTARG ;;
    t) raw_count=$OPTARG ;;
    h) usage; exit 0 ;;
    :) printf 'greet-opts.sh: option -%s requires an argument\n' "$OPTARG" >&2; exit 2 ;;
    \?) printf 'greet-opts.sh: invalid option: -%s\n' "$OPTARG" >&2; exit 2 ;;
  esac
done
shift $((OPTIND - 1))
if [ "$#" -gt 0 ]; then
  printf 'greet-opts.sh: unexpected argument: %s\n' "$1" >&2
  exit 2
fi
if ! [[ $raw_count =~ ^[0-9]+$ ]]; then
  printf 'greet-opts.sh: bad count: %s\n' "$raw_count" >&2
  exit 2
fi
count=$((10#$raw_count))
if [ "$count" -lt 1 ] || [ "$count" -gt 5 ]; then
  printf 'greet-opts.sh: bad count: %s\n' "$raw_count" >&2
  exit 2
fi
line="Hello, $name!"
if [ "$upper" -eq 1 ]; then
  line=${line^^}
fi
for ((i = 1; i <= count; i++)); do
  printf '%s\n' "$line"
done
