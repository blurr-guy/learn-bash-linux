#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: signal-demo.sh SIGNAL" >&2; exit 2; fi
case $1 in
  HUP) sig=HUP; trap 'echo caught=HUP; exit 129' HUP ;;
  INT) sig=INT; trap 'echo caught=INT; exit 130' INT ;;
  TERM) sig=TERM; trap 'echo caught=TERM; exit 143' TERM ;;
  *) echo "usage: signal-demo.sh SIGNAL" >&2; exit 2 ;;
esac
kill -s "$sig" $$
echo missed
exit 1
