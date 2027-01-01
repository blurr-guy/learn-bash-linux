#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then
  echo "usage: initials.sh FULLNAME" >&2
  exit 2
fi
name=$1
name=${name#"${name%%[![:space:]]*}"}
name=${name%"${name##*[![:space:]]}"}
if [ -z "$name" ]; then
  echo "initials.sh: empty name" >&2
  exit 2
fi
set -f
out=
for w in $name; do
  c=${w:0:1}
  out+=${c^^}
done
printf 'initials=%s\n' "$out"
