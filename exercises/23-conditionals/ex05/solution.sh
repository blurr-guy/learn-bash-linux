#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: valid-ip.sh IP" >&2; exit 2; fi
ip=$1
if [[ $ip =~ ^[0-9]{1,3}(\.[0-9]{1,3}){3}$ ]]; then
  IFS=. read -r -a parts <<< "$ip"
  ok=1
  for o in "${parts[@]}"; do
    if [[ $o == 0?* ]] || (( 10#$o > 255 )); then ok=0; fi
  done
else ok=0
fi
if [ "$ok" -eq 1 ]; then echo valid; exit 0; else echo invalid; exit 1; fi
